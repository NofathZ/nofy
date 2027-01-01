import Foundation

/// How to start a helper process: which program, its arguments and environment.
public struct BridgeLaunch: Sendable {
  public var executable: URL
  public var arguments: [String]
  public var environment: [String: String]

  public init(executable: URL, arguments: [String], environment: [String: String] = [:]) {
    self.executable = executable
    self.arguments = arguments
    self.environment = environment
  }
}

/// Reads what the system says is playing (a browser tab, a podcast app, anything that publishes
/// to Now Playing) by running the media bridge inside Apple's perl. Read-only data comes from a
/// long-running helper that prints a line per second; commands start a short one.
///
/// Uses an undocumented API. If the helper cannot start, exits, or stops answering, this provider
/// reports nothing and Music / Spotify keep working through AppleScript.
@MainActor
public final class SystemNowPlayingProvider: NowPlayingProvider {
  private let settings: Settings
  private let streamLaunch: BridgeLaunch?
  private let artworkLaunch: BridgeLaunch?
  private let commandLaunch: (NowPlayingCommand) -> BridgeLaunch?
  private let now: () -> Date
  private var helper: BridgeProcess?
  private var lastLaunch: Date?
  /// The newest line number seen from the helper and when it first showed up, on `now`'s clock.
  private var lastSeen: (sequence: Int, at: Date)?

  public init(
    settings: Settings,
    streamLaunch: BridgeLaunch?,
    artworkLaunch: BridgeLaunch? = nil,
    commandLaunch: @escaping (NowPlayingCommand) -> BridgeLaunch?,
    now: @escaping () -> Date = Date.init
  ) {
    self.settings = settings
    self.streamLaunch = streamLaunch
    self.artworkLaunch = artworkLaunch
    self.commandLaunch = commandLaunch
    self.now = now
  }

  /// The real setup: `library` is the bridge dylib inside the app; nil (not found) disables it.
  public static func standard(library: URL?, settings: Settings) -> SystemNowPlayingProvider {
    func launch(_ function: String, environment: [String: String] = [:]) -> BridgeLaunch? {
      guard let library else { return nil }
      return BridgeLaunch(
        executable: MediaBridgeConfig.hostExecutable,
        arguments: ["-e", MediaBridgeConfig.hostScript],
        environment: environment.merging([
          "NOFY_BRIDGE": library.path, "NOFY_FN": function,
        ]) { $1 })
    }
    return SystemNowPlayingProvider(
      settings: settings,
      streamLaunch: launch(MediaBridgeConfig.streamFunction),
      artworkLaunch: launch(MediaBridgeConfig.artworkFunction),
      commandLaunch: { command in
        launch(
          MediaBridgeConfig.sendFunction,
          environment: ["NOFY_MR_COMMAND": String(MediaBridgeConfig.commandNumber(command))])
      })
  }

  public func snapshot() async -> NowPlayingSnapshot {
    guard settings.browserMediaEnabled else {
      shutdown()
      return .nothingPlaying
    }
    startHelperIfNeeded()
    guard let helper, let latest = helper.latest() else { return .nothingPlaying }
    if lastSeen?.sequence != latest.sequence { lastSeen = (latest.sequence, now()) }
    guard let lastSeen, now().timeIntervalSince(lastSeen.at) <= MediaBridgeConfig.staleAfter,
      let info = SystemNowPlayingParser.parse(latest.line, now: now())
    else { return .nothingPlaying }
    return .playing(info)
  }

  public func artwork() async -> Data? {
    guard settings.browserMediaEnabled, let artworkLaunch else { return nil }
    guard
      let data = await BridgeProcess.collect(
        artworkLaunch, timeout: MediaBridgeConfig.artworkTimeout),
      data.count <= MediaBridgeConfig.maxArtworkBytes
    else { return nil }
    return data
  }

  public func send(_ command: NowPlayingCommand) async {
    guard settings.browserMediaEnabled, let launch = commandLaunch(command) else { return }
    _ = BridgeProcess.start(launch)
  }

  /// Stops the helper. It would also exit by itself within a second when Nofy quits.
  public func shutdown() {
    helper?.terminate()
    helper = nil
    lastSeen = nil
    lastLaunch = nil  // a deliberate stop is not a crash; starting again need not wait
  }

  private func startHelperIfNeeded() {
    if let helper, !helper.hasExited { return }
    guard let streamLaunch else { return }
    if let lastLaunch, now().timeIntervalSince(lastLaunch) < MediaBridgeConfig.restartDelay {
      return
    }
    lastLaunch = now()
    lastSeen = nil
    helper = BridgeProcess.start(streamLaunch)
  }
}

/// A child process whose stdout is read line by line on a background queue. The newest complete
/// line and its running number are kept under a lock; the provider polls them.
final class BridgeProcess: @unchecked Sendable {
  struct Line {
    var line: String
    var sequence: Int
  }

  private let process = Process()
  private let lock = NSLock()
  private var buffer = Data()
  private var newest: Line?
  private var count = 0
  private var exited = false

  static func start(_ launch: BridgeLaunch) -> BridgeProcess? {
    let bridge = BridgeProcess()
    guard bridge.run(launch) else { return nil }
    return bridge
  }

  var hasExited: Bool {
    lock.lock()
    defer { lock.unlock() }
    return exited
  }

  func latest() -> Line? {
    lock.lock()
    defer { lock.unlock() }
    return newest
  }

  func terminate() {
    if process.isRunning { process.terminate() }
  }

  /// Runs a short helper and returns everything it printed, or nil if it printed nothing, could
  /// not start, or was still running after `timeout` seconds (then it is killed).
  static func collect(_ launch: BridgeLaunch, timeout: TimeInterval) async -> Data? {
    await withCheckedContinuation { continuation in
      DispatchQueue.global(qos: .utility).async {
        let process = Process()
        let pipe = Pipe()
        configure(process, pipe: pipe, launch)
        do { try process.run() } catch {
          continuation.resume(returning: nil)
          return
        }
        let killer = DispatchWorkItem { if process.isRunning { process.terminate() } }
        DispatchQueue.global().asyncAfter(deadline: .now() + timeout, execute: killer)
        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        process.waitUntilExit()
        killer.cancel()
        continuation.resume(returning: data.isEmpty ? nil : data)
      }
    }
  }

  private static func configure(_ process: Process, pipe: Pipe, _ launch: BridgeLaunch) {
    process.executableURL = launch.executable
    process.arguments = launch.arguments
    process.environment = launch.environment
    process.standardOutput = pipe
    process.standardError = FileHandle.nullDevice
    process.standardInput = FileHandle.nullDevice
  }

  private func run(_ launch: BridgeLaunch) -> Bool {
    let pipe = Pipe()
    Self.configure(process, pipe: pipe, launch)
    pipe.fileHandleForReading.readabilityHandler = { [weak self] handle in
      let data = handle.availableData
      if data.isEmpty {
        handle.readabilityHandler = nil
        self?.markExited()
      } else {
        self?.append(data)
      }
    }
    process.terminationHandler = { [weak self] _ in self?.markExited() }
    do {
      try process.run()
      return true
    } catch {
      pipe.fileHandleForReading.readabilityHandler = nil
      return false
    }
  }

  private func append(_ data: Data) {
    lock.lock()
    defer { lock.unlock() }
    buffer.append(data)
    while let newline = buffer.firstIndex(of: 0x0A) {
      let lineData = buffer[buffer.startIndex..<newline]
      buffer.removeSubrange(buffer.startIndex...newline)
      if let line = String(data: lineData, encoding: .utf8) {
        count += 1
        newest = Line(line: line, sequence: count)
      }
    }
  }

  private func markExited() {
    lock.lock()
    defer { lock.unlock() }
    exited = true
  }
}

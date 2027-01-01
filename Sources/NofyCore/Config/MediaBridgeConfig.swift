import Foundation

public enum MediaBridgeConfig {
  /// Apple's own perl. It is Apple-signed, which is why macOS lets it read the system Now Playing
  /// state (see `docs/PRIVATE-APIS.md`).
  public static let hostExecutable = URL(fileURLWithPath: "/usr/bin/perl")
  public static let libraryName = "libNofyMediaBridge.dylib"

  /// No line from the helper for this long means it is stuck; show nothing.
  public static let staleAfter: TimeInterval = 5
  /// Wait at least this long before starting the helper again after it exits.
  public static let restartDelay: TimeInterval = 5

  /// The artwork helper is killed if it has not finished in this long.
  public static let artworkTimeout: TimeInterval = 4
  /// Larger than any real cover; anything bigger is ignored.
  public static let maxArtworkBytes = 5_000_000

  static let artworkFunction = "nofy_bridge_artwork"
  static let streamFunction = "nofy_bridge_stream"
  static let sendFunction = "nofy_bridge_send"

  /// Loads the bridge dylib named in the environment and runs one of its functions as a perl XS
  /// sub. The paths come from the environment, so nothing needs quoting.
  static let hostScript = """
    use DynaLoader;
    my $lib = DynaLoader::dl_load_file($ENV{NOFY_BRIDGE}, 0) or exit 2;
    my $sym = DynaLoader::dl_find_symbol($lib, $ENV{NOFY_FN}) or exit 3;
    my $xsub = DynaLoader::dl_install_xsub("main::nofy", $sym);
    &$xsub();
    """

  /// MediaRemote command numbers.
  static func commandNumber(_ command: NowPlayingCommand) -> Int {
    switch command {
    case .playPause: 2
    case .next: 4
    case .previous: 5
    }
  }
}

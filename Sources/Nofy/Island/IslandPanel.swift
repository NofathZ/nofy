import AppKit

final class IslandPanel: NSPanel {
  init(frame: CGRect, hideInFullScreen: Bool) {
    super.init(
      contentRect: frame,
      styleMask: [.borderless, .nonactivatingPanel],
      backing: .buffered,
      defer: false
    )
    isOpaque = false
    backgroundColor = .clear
    hasShadow = false
    level = .statusBar
    isMovable = false
    hidesOnDeactivate = false
    isReleasedWhenClosed = false
    setAccessibilityLabel("Nofy island")
    applyFullScreenBehavior(hideInFullScreen: hideInFullScreen)
  }

  func applyFullScreenBehavior(hideInFullScreen: Bool) {
    var behavior: NSWindow.CollectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle]
    if !hideInFullScreen { behavior.insert(.fullScreenAuxiliary) }
    collectionBehavior = behavior
  }

  override var canBecomeKey: Bool { false }
  override var canBecomeMain: Bool { false }
}

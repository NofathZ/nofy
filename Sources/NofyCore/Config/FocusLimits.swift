public enum FocusLimits {
  public static let minSeconds = 60
  public static let maxSeconds = 8 * 3600
  public static let defaultSeconds = 25 * 60
  public static let presetMinutes = [15, 25, 50]
  public static let tickInterval: Duration = .milliseconds(250)
  public static let finishedBannerDuration: Duration = .seconds(4)
}

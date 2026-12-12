public enum IslandStyle: String, CaseIterable, Sendable, Codable {
  case floating
  case attached

  public static let `default`: IslandStyle = .floating
}

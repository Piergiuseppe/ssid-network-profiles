import Foundation

struct ProfileStore {
    private static let supportDirectory = FileManager.default.homeDirectoryForCurrentUser
        .appendingPathComponent("Library/Application Support")

    private let fileURL = supportDirectory.appendingPathComponent("WiFiProfiles/profiles.json")
    // Releases up to 1.1.0 keep their profiles here, and an update must still find them.
    private let legacyFileURL = supportDirectory.appendingPathComponent("WiFiProfili/profiles.json")

    func load() -> StoreData {
        (try? read(from: fileURL)) ?? (try? read(from: legacyFileURL)) ?? StoreData()
    }

    func save(_ data: StoreData) {
        try? FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        try? write(data, to: fileURL)
    }

    func read(from url: URL) throws -> StoreData {
        try JSONDecoder().decode(StoreData.self, from: Data(contentsOf: url))
    }

    func write(_ data: StoreData, to url: URL) throws {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        try encoder.encode(data).write(to: url, options: .atomic)
    }
}

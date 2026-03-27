import Foundation

final class MockNetworkManager: NetworkManager {
    private var storedRecords: [BookRecord]

    init() {
        let alpha = LocationPoint(
            latitude: 1.3521,
            longitude: 103.8198,
            aqi: 42,
            name: "Central Singapore, Singapore",
            nickname: "Home"
        )
        let beta = LocationPoint(
            latitude: 1.3000,
            longitude: 103.8000,
            aqi: 67,
            name: "Queenstown, Singapore",
            nickname: "Office"
        )
        let gamma = LocationPoint(
            latitude: 1.3400,
            longitude: 103.9600,
            aqi: 55,
            name: "Bedok, Singapore",
            nickname: "Client"
        )

        storedRecords = [
            BookRecord(locationA: alpha, locationB: beta, price: 54, createdAt: .now.addingTimeInterval(-86_400 * 2)),
            BookRecord(locationA: beta, locationB: gamma, price: 61, createdAt: .now.addingTimeInterval(-86_400 * 9))
        ]
    }

    func fetchAQI(latitude: Double, longitude: Double) async throws -> Int {
        let seed = abs(Int((latitude * 1000).rounded()) + Int((longitude * 1000).rounded()))
        return 25 + (seed % 120)
    }

    func reverseGeocode(latitude: Double, longitude: Double) async throws -> String {
        let lat = String(format: "%.3f", latitude)
        let lng = String(format: "%.3f", longitude)
        return "Zone \(lat), Sector \(lng)"
    }

    func createBookRecord(_ record: BookRecord) async throws -> BookRecord {
        storedRecords.insert(record, at: 0)
        return record
    }

    func fetchBookRecords() async throws -> [BookRecord] {
        storedRecords
    }
}

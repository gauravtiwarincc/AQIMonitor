import Foundation
import CoreLocation

struct LocationPoint: Identifiable, Codable, Equatable {
    let id: UUID
    let latitude: Double
    let longitude: Double
    let aqi: Int
    let name: String
    var nickname: String?

    init(
        id: UUID = UUID(),
        latitude: Double,
        longitude: Double,
        aqi: Int,
        name: String,
        nickname: String? = nil
    ) {
        self.id = id
        self.latitude = latitude
        self.longitude = longitude
        self.aqi = aqi
        self.name = name
        self.nickname = nickname
    }

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }

    var displayName: String {
        nickname?.isEmpty == false ? nickname ?? name : name
    }

    var shortAQI: String {
        "\(aqi)"
    }
}

struct BookRecord: Identifiable, Codable, Equatable {
    let id: UUID
    let locationA: LocationPoint
    let locationB: LocationPoint
    let price: Double
    let createdAt: Date

    init(
        id: UUID = UUID(),
        locationA: LocationPoint,
        locationB: LocationPoint,
        price: Double,
        createdAt: Date = .now
    ) {
        self.id = id
        self.locationA = locationA
        self.locationB = locationB
        self.price = price
        self.createdAt = createdAt
    }
}

enum LocationSlot: String, CaseIterable, Codable {
    case a = "A"
    case b = "B"
}

struct CoordinateKey: Hashable {
    let latitude: Int
    let longitude: Int

    init(latitude: Double, longitude: Double) {
        self.latitude = Int((latitude * 1000).rounded())
        self.longitude = Int((longitude * 1000).rounded())
    }
}

struct BookingSummary {
    let totalRecords: Int
    let totalPrice: Double
}

import Foundation
import Alamofire

protocol NetworkManager {
    func fetchAQI(latitude: Double, longitude: Double) async throws -> Int
    func reverseGeocode(latitude: Double, longitude: Double) async throws -> String
    func createBookRecord(_ record: BookRecord) async throws -> BookRecord
    func fetchBookRecords() async throws -> [BookRecord]
}

enum NetworkError: LocalizedError {
    case invalidURL
    case apiError(String)
    case missingToken

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "The request URL is invalid."
        case .apiError(let message):
            return message
        case .missingToken:
            return "Missing WAQI token. Set `WAQI_TOKEN` in the scheme environment."
        }
    }
}

final class APIClient: NetworkManager {

    private let token: String
    private let decoder = JSONDecoder()
    private let encoder = JSONEncoder()

    init(token: String? = ProcessInfo.processInfo.environment["WAQI_TOKEN"]) {
        self.token = token ?? ""
        decoder.dateDecodingStrategy = .iso8601
        encoder.dateEncodingStrategy = .iso8601
    }

    // MARK: - AQI

    func fetchAQI(latitude: Double, longitude: Double) async throws -> Int {
        guard !token.isEmpty else {
            throw NetworkError.missingToken
        }

        let urlString = "https://api.waqi.info/feed/geo:\(latitude);\(longitude)/?token=\(token)"
        let response: AQIResponse = try await performRequest(urlString: urlString, method: .get)

        guard response.status == "ok", let aqi = response.data.aqi else {
            throw NetworkError.apiError("Unable to fetch AQI.")
        }

        return aqi
    }

    // MARK: - Reverse Geocode

    func reverseGeocode(latitude: Double, longitude: Double) async throws -> String {
        let urlString = "https://api.bigdatacloud.net/data/reverse-geocode-client?latitude=\(latitude)&longitude=\(longitude)&localityLanguage=en"

        let response: ReverseGeocodeResponse = try await performRequest(urlString: urlString, method: .get)

        let names = response.localityInfo.administrative
            .sorted { ($0.order ?? 0) > ($1.order ?? 0) }
            .map(\.name)
            .filter { !$0.isEmpty }

        if names.count >= 2 {
            return "\(names[0]), \(names[1])"
        }

        return names.first
        ?? response.locality
        ?? response.city
        ?? "Unknown Location"
    }

    // MARK: - Books

    func createBookRecord(_ record: BookRecord) async throws -> BookRecord {
        let urlString = "https://example.com/books"
        return try await performRequest(urlString: urlString, method: .post, body: record)
    }

    func fetchBookRecords() async throws -> [BookRecord] {
        let urlString = "https://example.com/books"
        return try await performRequest(urlString: urlString, method: .get)
    }

    // MARK: - Core Request (GET)

    private func performRequest<Response: Decodable>(
        urlString: String,
        method: HTTPVerb
    ) async throws -> Response {

        guard let url = URL(string: urlString) else {
            throw NetworkError.invalidURL
        }

        let response = await AF.request(url, method: method.alamofireMethod)
            .validate()
            .serializingDecodable(Response.self, decoder: decoder)
            .response

        switch response.result {
        case .success(let value):
            return value
        case .failure(let error):
            throw error
        }
    }

    // MARK: - Core Request (POST)

    private func performRequest<Response: Decodable, Body: Encodable>(
        urlString: String,
        method: HTTPVerb,
        body: Body
    ) async throws -> Response {

        guard let url = URL(string: urlString) else {
            throw NetworkError.invalidURL
        }

        let response = await AF.request(
            url,
            method: method.alamofireMethod,
            parameters: body,
            encoder: JSONParameterEncoder.default
        )
        .validate()
        .serializingDecodable(Response.self, decoder: decoder)
        .response

        switch response.result {
        case .success(let value):
            return value
        case .failure(let error):
            throw error
        }
    }
}

// MARK: - HTTP Verb

enum HTTPVerb {
    case get
    case post

    var alamofireMethod: HTTPMethod {
        switch self {
        case .get: return .get
        case .post: return .post
        }
    }
}

// MARK: - Models

private struct AQIResponse: Decodable {
    let status: String
    let data: AQIData
}

private struct AQIData: Decodable {
    let aqi: Int?
}

private struct ReverseGeocodeResponse: Decodable {
    let locality: String?
    let city: String?
    let localityInfo: LocalityInfo
}

private struct LocalityInfo: Decodable {
    let administrative: [AdministrativeArea]
}

private struct AdministrativeArea: Decodable {
    let name: String
    let order: Int?
}

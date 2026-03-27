import Foundation
import MapKit
import Combine

@MainActor
final class MapViewModel: ObservableObject {
    enum Screen {
        case map
        case nickname
        case booking
        case history
    }

    @Published var currentScreen: Screen = .map
    @Published var region: MKCoordinateRegion
    @Published var currentLocation: LocationPoint?
    @Published var locationA: LocationPoint?
    @Published var locationB: LocationPoint?
    @Published var nicknameText = ""
    @Published var activeNicknameSlot: LocationSlot = .a
    @Published var historyRecords: [BookRecord] = []
    @Published var isLoading = false
    @Published var isSubmitting = false
    @Published var errorMessage: String?

    private let networkManager: NetworkManager
    private var cachedLocations: [CoordinateKey: LocationPoint] = [:]
    private var refreshTask: Task<Void, Never>?

    init(networkManager: NetworkManager) {
        self.networkManager = networkManager
        self.region = MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: 1.3521, longitude: 103.8198),
            span: MKCoordinateSpan(latitudeDelta: 0.02, longitudeDelta: 0.02)
        )
    }

    var currentAQIText: String {
        currentLocation?.shortAQI ?? "--"
    }

    var actionButtonTitle: String {
        if locationA == nil {
            return "Set A"
        }

        if locationB == nil {
            return "Set B"
        }

        return "Book"
    }

    var canBook: Bool {
        locationA != nil && locationB != nil
    }

    var computedPrice: Double {
        guard let locationA, let locationB else {
            return 0
        }

        return Double(max(0, (locationA.aqi + locationB.aqi) / 2))
    }

    var summary: BookingSummary {
        BookingSummary(
            totalRecords: historyRecords.count,
            totalPrice: historyRecords.reduce(0) { $0 + $1.price }
        )
    }

    func loadInitialData() async {
        guard currentLocation == nil else {
            return
        }

        await refreshLocation(for: region.center)
    }

    func mapDidMove(to region: MKCoordinateRegion) {
        refreshTask?.cancel()
        refreshTask = Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(350))
            guard !Task.isCancelled else { return }
            await self?.refreshLocation(for: region.center)
        }
    }

    func primaryActionTapped() async {
        if locationA == nil {
            assignCurrentLocation(to: .a)
            return
        }

        if locationB == nil {
            assignCurrentLocation(to: .b)
            return
        }

        currentScreen = .booking
    }

    func openNicknameEditor(for slot: LocationSlot) {
        activeNicknameSlot = slot
        nicknameText = location(for: slot)?.nickname ?? ""
        currentScreen = .nickname
    }

    func saveNickname() {
        let trimmedNickname = nicknameText.trimmingCharacters(in: .whitespacesAndNewlines)
        updateNickname(trimmedNickname.isEmpty ? nil : trimmedNickname, for: activeNicknameSlot)
        currentScreen = .map
    }

    func submitBooking() async {
        guard let locationA, let locationB else {
            return
        }

        isSubmitting = true
        defer { isSubmitting = false }

        do {
            let record = BookRecord(locationA: locationA, locationB: locationB, price: computedPrice)
            let savedRecord = try await networkManager.createBookRecord(record)
            historyRecords.insert(savedRecord, at: 0)
            currentScreen = .history
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func loadHistory() async {
        guard historyRecords.isEmpty else {
            return
        }

        do {
            historyRecords = try await networkManager.fetchBookRecords()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func openHistory() {
        currentScreen = .history
    }

    func selectHistoryRecord(_ record: BookRecord) {
        locationA = record.locationA
        locationB = record.locationB
        cache(location: record.locationA)
        cache(location: record.locationB)
        currentLocation = record.locationA
        region = MKCoordinateRegion(
            center: record.locationA.coordinate,
            span: MKCoordinateSpan(latitudeDelta: 0.02, longitudeDelta: 0.02)
        )
        currentScreen = .map
    }

    func resetToMap() {
        locationA = nil
        locationB = nil
        nicknameText = ""
        currentScreen = .map
    }

    func dismissError() {
        errorMessage = nil
    }

    func title(for slot: LocationSlot) -> String {
        location(for: slot)?.displayName ?? "location name"
    }

    func subtitle(for slot: LocationSlot) -> String {
        location(for: slot)?.shortAQI ?? ""
    }

    private func refreshLocation(for coordinate: CLLocationCoordinate2D) async {
        let key = CoordinateKey(latitude: coordinate.latitude, longitude: coordinate.longitude)

        if let cachedLocation = cachedLocations[key] {
            currentLocation = cachedLocation
            syncAssignedLocations(with: cachedLocation)
            return
        }

        isLoading = true
        defer { isLoading = false }

        do {
            async let aqi = networkManager.fetchAQI(latitude: coordinate.latitude, longitude: coordinate.longitude)
            async let name = networkManager.reverseGeocode(latitude: coordinate.latitude, longitude: coordinate.longitude)

            let location = LocationPoint(
                latitude: coordinate.latitude,
                longitude: coordinate.longitude,
                aqi: try await aqi,
                name: try await name
            )

            currentLocation = location
            cache(location: location)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func assignCurrentLocation(to slot: LocationSlot) {
        guard let currentLocation else {
            return
        }

        switch slot {
        case .a:
            locationA = currentLocation
        case .b:
            locationB = currentLocation
        }
    }

    private func updateNickname(_ nickname: String?, for slot: LocationSlot) {
        switch slot {
        case .a:
            guard var locationA else { return }
            locationA.nickname = nickname
            self.locationA = locationA
            cache(location: locationA)
        case .b:
            guard var locationB else { return }
            locationB.nickname = nickname
            self.locationB = locationB
            cache(location: locationB)
        }
    }

    private func location(for slot: LocationSlot) -> LocationPoint? {
        switch slot {
        case .a:
            locationA
        case .b:
            locationB
        }
    }

    private func cache(location: LocationPoint) {
        cachedLocations[CoordinateKey(latitude: location.latitude, longitude: location.longitude)] = location
        syncAssignedLocations(with: location)
    }

    private func syncAssignedLocations(with location: LocationPoint) {
        let key = CoordinateKey(latitude: location.latitude, longitude: location.longitude)

        if let locationA, CoordinateKey(latitude: locationA.latitude, longitude: locationA.longitude) == key {
            self.locationA = location
        }

        if let locationB, CoordinateKey(latitude: locationB.latitude, longitude: locationB.longitude) == key {
            self.locationB = location
        }
    }
}

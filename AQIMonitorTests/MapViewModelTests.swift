import Testing
@testable import AQIMonitor

struct MapViewModelTests {
    @Test
    func coordinateKeyRoundsToThreeDecimals() {
        let lhs = CoordinateKey(latitude: 1.2344, longitude: 103.9874)
        let rhs = CoordinateKey(latitude: 1.23449, longitude: 103.98749)

        #expect(lhs == rhs)
    }

    @MainActor
    @Test
    func summaryTotalsUseLoadedHistory() async {
        let viewModel = MapViewModel(networkManager: MockNetworkManager())
        await viewModel.loadHistory()

        let summary = viewModel.summary

        #expect(summary.totalRecords == 2)
        #expect(summary.totalPrice == 115)
    }
}

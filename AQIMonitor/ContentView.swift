//
//  ContentView.swift
//  AQIMonitor
//
//  Created by Gaurav Tiwari on 26/03/26.
//

import SwiftUI

struct ContentView: View {
    @AppStorage("useMockNetwork") private var useMockNetwork = true

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                Text(useMockNetwork ? "Mock API" : "Live API")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.secondary)

                Spacer()

                Toggle("", isOn: $useMockNetwork)
                    .labelsHidden()
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            .background(Color.white)

            FlowContainer(networkManager: useMockNetwork ? MockNetworkManager() : APIClient())
                .id(useMockNetwork)
        }
    }
}

private struct FlowContainer: View {
    @StateObject private var viewModel: MapViewModel

    init(networkManager: NetworkManager) {
        _viewModel = StateObject(wrappedValue: MapViewModel(networkManager: networkManager))
    }

    var body: some View {
        Group {
            switch viewModel.currentScreen {
            case .map:
                MainMapView(viewModel: viewModel)
            case .nickname:
                NicknameView(viewModel: viewModel)
            case .booking:
                BookingView(viewModel: viewModel)
            case .history:
                HistoryView(viewModel: viewModel)
            }
        }
        .animation(.easeInOut(duration: 0.2), value: viewModel.currentScreen)
    }
}

#Preview {
    ContentView()
}

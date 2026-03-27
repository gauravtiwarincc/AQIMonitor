import SwiftUI
import MapKit


// MARK: - Main View

struct MainMapView: View {
    @ObservedObject var viewModel: MapViewModel
    @StateObject private var locationManager = LocationManager()

    var body: some View {
        ZStack {
            Map(coordinateRegion: $viewModel.region, interactionModes: .all)
                .ignoresSafeArea()
                .onChange(of: viewModel.region.center.latitude) { _, _ in
                    viewModel.mapDidMove(to: viewModel.region)
                }
                .onChange(of: viewModel.region.center.longitude) { _, _ in
                    viewModel.mapDidMove(to: viewModel.region)
                }

            Image(systemName: "mappin.circle.fill")
                .font(.system(size: 42))
                .foregroundStyle(.black, .white)
                .offset(y: -20)
                .shadow(radius: 8)

            VStack {
                HStack {
                    Spacer()
                    AQICardView(aqi: viewModel.currentAQIText, isLoading: viewModel.isLoading)
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)

                Spacer()

                HStack(alignment: .bottom, spacing: 12) {
                    VStack(spacing: 8) {
                        LocationCardButton(
                            slot: .a,
                            title: viewModel.title(for: .a),
                            subtitle: viewModel.subtitle(for: .a)
                        ) {
                            viewModel.openNicknameEditor(for: .a)
                        }

                        LocationCardButton(
                            slot: .b,
                            title: viewModel.title(for: .b),
                            subtitle: viewModel.subtitle(for: .b)
                        ) {
                            viewModel.openNicknameEditor(for: .b)
                        }
                    }

                    Button {
                        Task {
                            await viewModel.primaryActionTapped()
                        }
                    } label: {
                        Text("V")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundStyle(.black)
                            .frame(maxWidth: .infinity, minHeight: 114)
                            .background(Color(hex: "#F8C63D"))
                            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                            .overlay(alignment: .top) {
                                Text(viewModel.actionButtonTitle)
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundStyle(.black.opacity(0.65))
                                    .padding(.top, 10)
                            }
                    }
                    .frame(width: 100)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 20)
            }
        }

        //  Request permission on launch
        .task {
            locationManager.requestPermission()
            await viewModel.loadInitialData()
        }

        // Listen to location updates
        .onChange(of: locationManager.location) { location in
            guard let location = location else { return }

            let coordinate = location.coordinate

            // Move map to user location
            viewModel.region.center = coordinate

            // Trigger AQI fetch
            viewModel.mapDidMove(to: viewModel.region)
        }

        // Handle permission denied
        .onChange(of: locationManager.isAuthorized) { isAuthorized in
            if !isAuthorized {
                viewModel.errorMessage = "Location permission denied. Please enable it in Settings."
            }
        }

        .overlay(alignment: .bottomTrailing) {
            if viewModel.canBook {
                Button("History") {
                    viewModel.openHistory()
                }
                .font(.system(size: 14, weight: .semibold))
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(.ultraThinMaterial)
                .clipShape(Capsule())
                .padding(.trailing, 20)
                .padding(.bottom, 160)
            }
        }

        .alert("Error", isPresented: Binding(get: {
            viewModel.errorMessage != nil
        }, set: { isPresented in
            if !isPresented {
                viewModel.dismissError()
            }
        })) {
            Button("OK", role: .cancel) {
                viewModel.dismissError()
            }
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
    }
}

// MARK: - Subviews

private struct AQICardView: View {
    let aqi: String
    let isLoading: Bool

    var body: some View {
        HStack(spacing: 12) {
            Text("aqi")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(.secondary)

            if isLoading {
                ProgressView()
                    .tint(.black)
            } else {
                Text(aqi)
                    .font(.system(size: 30, weight: .heavy))
                    .foregroundStyle(.black)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}

private struct LocationCardButton: View {
    let slot: LocationSlot
    let title: String
    let subtitle: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Text(slot.rawValue)
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(.black)

                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(.black)
                        .lineLimit(1)

                    if !subtitle.isEmpty {
                        Text("aqi \(subtitle)")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(.secondary)
                    }
                }

                Spacer(minLength: 0)
            }
            .padding(16)
            .frame(maxWidth: .infinity, minHeight: 54, alignment: .leading)
            .background(Color(hex: "#F2F2F2"))
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Preview

#Preview {
    MainMapView(viewModel: MapViewModel(networkManager: MockNetworkManager()))
}

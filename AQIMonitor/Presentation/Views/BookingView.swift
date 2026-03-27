import SwiftUI

struct BookingView: View {
    @ObservedObject var viewModel: MapViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            BookingLocationBlock(
                slot: .a,
                title: viewModel.title(for: .a),
                aqi: viewModel.locationA?.shortAQI ?? "--",
                nickname: viewModel.locationA?.nickname
            )

            Divider()

            BookingLocationBlock(
                slot: .b,
                title: viewModel.title(for: .b),
                aqi: viewModel.locationB?.shortAQI ?? "--",
                nickname: viewModel.locationB?.nickname
            )

            Spacer()

            HStack {
                Text("price")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(.secondary)

                Spacer()

                Text(viewModel.computedPrice.formatted(.number.precision(.fractionLength(0))))
                    .font(.system(size: 34, weight: .heavy))
            }

            Button {
                Task {
                    await viewModel.submitBooking()
                }
            } label: {
                if viewModel.isSubmitting {
                    ProgressView()
                        .frame(maxWidth: .infinity, minHeight: 54)
                        .tint(.black)
                        .background(Color(hex: "#F8C63D"))
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                } else {
                    Text("V")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundStyle(.black)
                        .frame(maxWidth: .infinity, minHeight: 54)
                        .background(Color(hex: "#F8C63D"))
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Color.white)
    }
}

private struct BookingLocationBlock: View {
    let slot: LocationSlot
    let title: String
    let aqi: String
    let nickname: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 12) {
                Text(slot.rawValue)
                    .font(.system(size: 26, weight: .bold))
                Text(title)
                    .font(.system(size: 20, weight: .bold))
            }

            HStack {
                Text("aqi")
                    .foregroundStyle(.secondary)
                    .font(.system(size: 14, weight: .semibold))
                Spacer()
                Text(aqi)
                    .font(.system(size: 20, weight: .bold))
            }

            if let nickname, !nickname.isEmpty {
                HStack {
                    Text("nickname")
                        .foregroundStyle(.secondary)
                        .font(.system(size: 14, weight: .semibold))
                    Spacer()
                    Text(nickname)
                        .font(.system(size: 20, weight: .bold))
                }
            }
        }
    }
}

#Preview {
    BookingView(viewModel: MapViewModel(networkManager: MockNetworkManager()))
}

import SwiftUI

struct NicknameView: View {
    @ObservedObject var viewModel: MapViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            EditableLocationHeader(
                slot: viewModel.activeNicknameSlot,
                title: viewModel.title(for: viewModel.activeNicknameSlot),
                subtitle: viewModel.subtitle(for: viewModel.activeNicknameSlot)
            )

            Spacer()

            TextField("nickname", text: $viewModel.nicknameText)
                .textInputAutocapitalization(.words)
                .padding()
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(Color.black.opacity(0.08), lineWidth: 1)
                }

            Button {
                viewModel.saveNickname()
            } label: {
                Text("V")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundStyle(.black)
                    .frame(maxWidth: .infinity, minHeight: 54)
                    .background(Color(hex: "#F8C63D"))
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Color.white)
    }
}

private struct EditableLocationHeader: View {
    let slot: LocationSlot
    let title: String
    let subtitle: String

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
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
                Text(subtitle.isEmpty ? "--" : subtitle)
                    .font(.system(size: 20, weight: .bold))
            }
            .padding(.leading, 44)
        }
    }
}

#Preview {
    NicknameView(viewModel: MapViewModel(networkManager: MockNetworkManager()))
}

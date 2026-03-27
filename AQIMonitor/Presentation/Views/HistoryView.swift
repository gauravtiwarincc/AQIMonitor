import SwiftUI

struct HistoryView: View {
    @ObservedObject var viewModel: MapViewModel

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                SummaryCell(title: "Total Count", value: "\(viewModel.summary.totalRecords)")
                SummaryCell(title: "Total Price", value: viewModel.summary.totalPrice.formatted(.number.precision(.fractionLength(0))))
            }
            .padding(.vertical, 24)
            .background(Color(hex: "#F4F4F4"))

            List(viewModel.historyRecords) { record in
                Button {
                    viewModel.selectHistoryRecord(record)
                } label: {
                    VStack(alignment: .leading, spacing: 12) {
                        HistoryRowItem(slot: .a, title: record.locationA.displayName)
                        HistoryRowItem(slot: .b, title: record.locationB.displayName)
                    }
                    .padding(.vertical, 10)
                }
                .buttonStyle(.plain)
                .listRowInsets(EdgeInsets(top: 8, leading: 20, bottom: 8, trailing: 20))
            }
            .listStyle(.plain)

            Button("Reset") {
                viewModel.resetToMap()
            }
            .font(.system(size: 16, weight: .bold))
            .padding(.bottom, 12)
        }
        .task {
            await viewModel.loadHistory()
        }
    }
}

private struct SummaryCell: View {
    let title: String
    let value: String

    var body: some View {
        VStack(spacing: 8) {
            Text(title)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(.secondary)
            Text(value)
                .font(.system(size: 34, weight: .heavy))
                .foregroundStyle(.black)
        }
        .frame(maxWidth: .infinity)
    }
}

private struct HistoryRowItem: View {
    let slot: LocationSlot
    let title: String

    var body: some View {
        HStack(spacing: 14) {
            Text(slot.rawValue)
                .font(.system(size: 26, weight: .bold))
                .foregroundStyle(.black)
            Text(title)
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(.black)
                .lineLimit(1)
            Spacer()
        }
    }
}

#Preview {
    HistoryView(viewModel: MapViewModel(networkManager: MockNetworkManager()))
}

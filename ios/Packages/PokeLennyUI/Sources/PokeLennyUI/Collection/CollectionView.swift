import SwiftUI

public struct CollectionView: View {
    @Bindable private var store: AppStore

    public init(store: AppStore) {
        self.store = store
    }

    public var body: some View {
        let strings = store.strings
        let entries = store.collectionEntries

        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text(strings.collection)
                    .font(.largeTitle.bold())
                Text(strings.collectionSummary(loadedCount: entries.count, capturedCount: entries.filter(\.isCaptured).count))
                    .foregroundStyle(.secondary)

                LazyVGrid(columns: [GridItem(.adaptive(minimum: 220), spacing: 16)], spacing: 16) {
                    ForEach(entries, id: \.id) { entry in
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                Text(entry.displayName)
                                    .font(.headline)
                                Spacer()
                                Text(entry.isCaptured ? strings.capturedLabel : strings.missingLabel)
                                    .font(.caption.weight(.semibold))
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 6)
                                    .background((entry.isCaptured ? Color.green : Color.gray).opacity(0.18), in: Capsule())
                            }
                            if let title = entry.title {
                                Text(title)
                                    .foregroundStyle(.secondary)
                            }
                            Text(strings.stageValue(entry.stage))
                                .font(.caption.weight(.semibold))
                            Text(strings.questionCount(entry.questionCount))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .padding(18)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
                    }
                }

                Button(strings.back) {
                    store.returnHome()
                }
                .buttonStyle(.bordered)
            }
            .padding(24)
        }
    }
}

import Library
import SwiftUI

@MainActor
public struct MetadataFormView<M: ReportMetadata>: View {
    @State private var entries: [(key: String, value: String)] = []
    @State private var isLoading = true

    let url: URL
    let title: String

    public init(url: URL, title: String) {
        self.url = url
        self.title = title
    }

    public var body: some View {
        FormView {
            if !isLoading {
                Section {
                    ForEach(entries, id: \.key) { entry in
                        FormTextItem(LocalizedStringKey(entry.key), entry.value)
                    }
                }
            }
        }
        .overlay {
            if isLoading {
                ProgressView()
            } else if entries.isEmpty {
                Text("Empty")
                    .foregroundStyle(.secondary)
            }
        }
        .onAppear {
            Task.detached {
                let loaded = loadEntries()
                await MainActor.run {
                    entries = loaded
                    isLoading = false
                }
            }
        }
        .navigationTitle(title)
    }

    private nonisolated func loadEntries() -> [(key: String, value: String)] {
        guard let data = try? Data(contentsOf: url),
              let metadata = try? JSONDecoder().decode(M.self, from: data)
        else {
            return []
        }
        return metadata.orderedEntries
    }
}

import SwiftUI

// Search sheet for adding a city. Calls `onAdd` with the picked city, then closes.
struct AddLocationView: View {
    var onAdd: (SavedLocation) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var searchText = ""
    @State private var results: [SavedLocation] = []

    var body: some View {
        NavigationStack {
            List(results) { city in
                Button {
                    onAdd(city)
                    dismiss()
                } label: {
                    VStack(alignment: .leading) {
                        Text(city.name)
                        Text(city.region)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }
                .tint(.primary)
            }
            .navigationTitle("Add Location")
            .navigationBarTitleDisplayMode(.inline)
            .searchable(text: $searchText, prompt: "City name")
            // Searches when Return is pressed.
            .onSubmit(of: .search) {
                Task {
                    results = (try? await OpenMeteo.searchCities(searchText)) ?? []
                }
            }
            .toolbar {
                Button("Cancel") { dismiss() }
            }
        }
    }
}

#Preview {
    AddLocationView { _ in }
}

import SwiftUI

// Placeholder until the Settings screen is built.
struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Text("Settings")
                .navigationTitle("Settings")
                .toolbar {
                    Button("Done") { dismiss() }
                }
        }
    }
}

#Preview {
    SettingsView()
}

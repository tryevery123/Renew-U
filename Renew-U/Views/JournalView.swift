import SwiftUI
import LocalAuthentication
import SwiftData

@MainActor
class JournalViewModel: ObservableObject {
    @Published var entries: [JournalEntryModel] = []
    @Published var isLocked: Bool = true
    @Published var showAuthError: Bool = false

    init() {
        loadEntries()
    }

    func loadEntries() {
        entries = PersistenceService.shared.fetchAllEntries()
    }

    func addEntry(mood: String, text: String, aiResponse: String? = nil) {
        PersistenceService.shared.addEntry(mood: mood, text: text, aiResponse: aiResponse)
        loadEntries()
    }

    func deleteEntry(_ entry: JournalEntryModel) {
        PersistenceService.shared.deleteEntry(entry)
        loadEntries()
    }

    func authenticate() {
        let context = LAContext()
        var error: NSError?
        if context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) {
            context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: "Unlock your journal") { success, _ in
                DispatchQueue.main.async {
                    self.isLocked = !success
                    if success {
                        self.loadEntries()
                    }
                }
            }
        } else {
            DispatchQueue.main.async {
                self.showAuthError = true
            }
        }
    }
}

struct JournalView: View {
    @StateObject private var viewModel = JournalViewModel()
    @State private var newEntryText = ""
    @State private var selectedMood = "😊"
    let moods = ["😊", "😐", "😢", "😠", "😴"]
    @State private var aiResponse: String? = nil
    @State private var isRequestingAI: Bool = false
    @State private var aiError: String? = nil
    
    var body: some View {
        NavigationView {
            VStack {
                if viewModel.isLocked {
                    Button(action: { viewModel.authenticate() }) {
                        Label("Unlock Journal", systemImage: "lock.fill")
                            .font(.title2)
                            .padding()
                            .background(Color(hex: "b7c9d7"))
                            .foregroundColor(.white)
                            .cornerRadius(12)
                    }
                    .accessibilityLabel("Unlock Journal with Face ID or Touch ID")
                    .alert(isPresented: $viewModel.showAuthError) {
                        Alert(title: Text("Biometrics Unavailable"), message: Text("Enable Face ID or Touch ID in device settings."), dismissButton: .default(Text("OK")))
                    }
                } else {
                    VStack(spacing: 16) {
                        HStack {
                            Picker("Mood", selection: $selectedMood) {
                                ForEach(moods, id: \.self) { mood in
                                    Text(mood)
                                }
                            }
                            .pickerStyle(SegmentedPickerStyle())
                            .accessibilityLabel("Select your mood")
                            Spacer()
                        }
                        TextEditor(text: $newEntryText)
                            .frame(height: 80)
                            .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.gray.opacity(0.3)))
                            .accessibilityLabel("Journal entry text")
                        Button(action: {
                            guard !newEntryText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
                            viewModel.addEntry(mood: selectedMood, text: newEntryText)
                            newEntryText = ""
                        }) {
                            Label("Add Entry", systemImage: "plus.circle.fill")
                                .font(.headline)
                                .padding(8)
                                .background(Color(hex: "3b5f7c"))
                                .foregroundColor(.white)
                                .cornerRadius(8)
                        }
                        .accessibilityLabel("Add journal entry")

                        Divider().padding(.vertical, 8)

                        HStack {
                            Label("Ask AI for guidance", systemImage: "sparkles")
                                .font(.headline)
                            Spacer()
                            if isRequestingAI { ProgressView() }
                        }
                        .accessibilityElement(children: .combine)

                        Button(action: {
                            let text = newEntryText.trimmingCharacters(in: .whitespacesAndNewlines)
                            guard !text.isEmpty else { return }
                            isRequestingAI = true
                            aiError = nil
                            aiResponse = nil
                            AIService.shared.generateGuidance(from: text) { result in
                                DispatchQueue.main.async {
                                    self.isRequestingAI = false
                                    switch result {
                                    case .success(let msg):
                                        self.aiResponse = msg
                                    case .failure(let err):
                                        self.aiError = err.localizedDescription
                                    }
                                }
                            }
                        }) {
                            Text("Get Gentle Guidance")
                                .font(.headline)
                                .frame(maxWidth: .infinity)
                                .padding(10)
                                .background(Color(hex: "6941C6"))
                                .foregroundColor(.white)
                                .cornerRadius(10)
                        }
                        .disabled(isRequestingAI)

                        if let aiError = aiError {
                            Text(aiError)
                                .font(.caption)
                                .foregroundColor(.red)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }

                        if let aiResponse = aiResponse {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Guidance")
                                    .font(.headline)
                                Text(aiResponse)
                                    .font(.body)
                                    .foregroundColor(.primary)
                            }
                            .padding()
                            .background(Color.white)
                            .cornerRadius(12)
                            .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
                        }
                    }
                    .padding()
                    List(viewModel.entries) { entry in
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text(entry.mood)
                                Text(entry.date, style: .date)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            Text(entry.text)
                                .font(.body)
                        }
                        .padding(.vertical, 4)
                        .accessibilityElement(children: .combine)
                    }
                    .listStyle(PlainListStyle())
                }
            }
            .navigationTitle("Journal")
        }
    }
}

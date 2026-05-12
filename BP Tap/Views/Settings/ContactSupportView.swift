import SwiftUI

struct ContactSupportView: View {
    @State private var selectedSubject: SupportSubject = .general
    @State private var customSubject = ""
    @State private var name = ""
    @State private var email = ""
    @State private var message = ""
    @State private var isSubmitting = false
    @State private var showSuccess = false
    @State private var errorMessage: String?

    private let backendURL = "https://feedback-board.iocompile67692.workers.dev"

    enum SupportSubject: String, CaseIterable {
        case general = "General"
        case featureSuggestion = "Feature Suggestion"
        case bugReport = "Bug Report"
        case usageQuestion = "Usage Question"
        case performanceIssue = "Performance Issue"
        case uiImprovement = "UI Improvement"
        case other = "Other"
    }

    private var isFormValid: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty &&
        !email.trimmingCharacters(in: .whitespaces).isEmpty &&
        email.contains("@") &&
        !message.trimmingCharacters(in: .whitespaces).isEmpty &&
        (selectedSubject != .other || !customSubject.trimmingCharacters(in: .whitespaces).isEmpty)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                subjectSection
                nameSection
                emailSection
                messageSection
                submitButton
            }
            .padding()
        }
        .navigationTitle("Contact Support")
        .navigationBarTitleDisplayMode(.inline)
        .alert("Thank You!", isPresented: $showSuccess) {
            Button("OK") {
                resetForm()
            }
        } message: {
            Text("Your feedback has been submitted successfully.")
        }
        .alert("Error", isPresented: .constant(errorMessage != nil)) {
            Button("OK") { errorMessage = nil }
        } message: {
            Text(errorMessage ?? "")
        }
    }

    @ViewBuilder
    private var subjectSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Subject")
                .font(.subheadline.bold())
                .foregroundStyle(.secondary)

            LazyVGrid(columns: [
                GridItem(.flexible(), spacing: 8),
                GridItem(.flexible(), spacing: 8)
            ], spacing: 8) {
                ForEach(SupportSubject.allCases, id: \.self) { subject in
                    Button {
                        selectedSubject = subject
                    } label: {
                        Text(subject.rawValue)
                            .font(.subheadline)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .frame(maxWidth: .infinity)
                            .background(selectedSubject == subject ? Color.blue : Color(.systemGray5))
                            .foregroundStyle(selectedSubject == subject ? .white : .primary)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                    .buttonStyle(.plain)
                }
            }

            if selectedSubject == .other {
                TextField("Please specify...", text: $customSubject)
                    .textFieldStyle(.roundedBorder)
                    .padding(.top, 4)
            }
        }
    }

    @ViewBuilder
    private var nameSection: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Name")
                .font(.subheadline.bold())
                .foregroundStyle(.secondary)
            TextField("Your name", text: $name)
                .textFieldStyle(.roundedBorder)
        }
    }

    @ViewBuilder
    private var emailSection: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Email")
                .font(.subheadline.bold())
                .foregroundStyle(.secondary)
            TextField("your@email.com", text: $email)
                .textFieldStyle(.roundedBorder)
                .keyboardType(.emailAddress)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
        }
    }

    @ViewBuilder
    private var messageSection: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Message")
                .font(.subheadline.bold())
                .foregroundStyle(.secondary)
            TextEditor(text: $message)
                .frame(minHeight: 120)
                .padding(4)
                .background(Color(.systemGray6))
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color(.systemGray4), lineWidth: 1)
                )
        }
    }

    @ViewBuilder
    private var submitButton: some View {
        Button {
            Task { await submitFeedback() }
        } label: {
            if isSubmitting {
                ProgressView()
                    .tint(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
            } else {
                Text("Submit Feedback")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
            }
        }
        .background(isFormValid ? Color.blue : Color.gray.opacity(0.4))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .disabled(!isFormValid || isSubmitting)
    }

    private func submitFeedback() async {
        isSubmitting = true
        defer { isSubmitting = false }

        let subjectValue = selectedSubject == .other ? customSubject : selectedSubject.rawValue

        guard let url = URL(string: "\(backendURL)/api/feedback") else {
            errorMessage = "Invalid server URL."
            return
        }

        let body: [String: String] = [
            "name": name.trimmingCharacters(in: .whitespaces),
            "email": email.trimmingCharacters(in: .whitespaces),
            "subject": subjectValue,
            "message": message.trimmingCharacters(in: .whitespaces),
            "app_name": "BP Tap"
        ]

        do {
            var request = URLRequest(url: url)
            request.httpMethod = "POST"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            request.httpBody = try JSONSerialization.data(withJSONObject: body)

            let (_, response) = try await URLSession.shared.data(for: request)

            if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 {
                showSuccess = true
            } else {
                errorMessage = "Failed to submit. Please try again."
            }
        } catch {
            errorMessage = "Network error: \(error.localizedDescription)"
        }
    }

    private func resetForm() {
        selectedSubject = .general
        customSubject = ""
        name = ""
        email = ""
        message = ""
    }
}

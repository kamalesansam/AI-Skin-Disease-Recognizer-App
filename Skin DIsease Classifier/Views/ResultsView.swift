import SwiftUI
import Charts

struct ResultsView: View {
    let classification: SkinDiseaseClassification
    @Environment(\.dismiss) var dismiss
    @State private var treatmentText = ""
    @State private var isLoading = false
    @State private var showError = false // Add this missing state variable
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Image Preview
                    if let image = classification.image {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFit()
                            .frame(maxHeight: 300)
                            .cornerRadius(12)
                            .shadow(radius: 5)
                    }
                    
                    // Top Prediction
                    VStack(spacing: 8) {
                        Text("Diagnosis")
                            .font(.headline)
                            .foregroundColor(.secondary)
                        
                        Text(classification.topPrediction.label)
                            .font(.title.bold())
                            .foregroundColor(.primary)
                        
                        Text("\(classification.topPrediction.confidence * 100, specifier: "%.1f")% confidence")
                            .font(.subheadline)
                            .foregroundColor(.blue)
                    }
                    .padding()
                    .background(RoundedRectangle(cornerRadius: 15).fill(Color(.systemGray6)))
                    
                    // Confidence Chart
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Confidence Levels")
                            .font(.headline)
                        
                        Chart(classification.sortedPredictions) { prediction in
                            BarMark(
                                x: .value("Confidence", prediction.confidence * 100),
                                y: .value("Condition", prediction.label)
                            )
                            .annotation(position: .trailing) {
                                Text("\(prediction.confidence * 100, specifier: "%.1f")%")
                                    .font(.caption)
                            }
                            .foregroundStyle(prediction.label == classification.topPrediction.label ? Color.blue : Color.gray)
                        }
                        .frame(height: CGFloat(classification.sortedPredictions.count) * 30 + 40)
                    }
                    .padding()
                    .background(RoundedRectangle(cornerRadius: 15).fill(Color(.systemGray6)))
                    
                    // Condition Information
                    VStack(alignment: .leading, spacing: 10) {
                        Text("About \(classification.topPrediction.label)")
                            .font(.headline)
                        
                        Text(informationForCondition(classification.topPrediction.label))
                            .font(.body)
                        
                        Divider()
                        
                        Text("When to see a doctor")
                            .font(.headline)
                        
                        Text("If you notice persistent skin changes, growths, or lesions that change in size, color, or texture, consult a dermatologist for proper evaluation.")
                            .font(.body)
                    }
                    .padding()
                    .background(RoundedRectangle(cornerRadius: 15).fill(Color(.systemGray6)))
                    
                    // Treatment Advice Section
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Treatment Plan")
                            .font(.headline.bold())
                        
                        if isLoading {
                            VStack {
                                ProgressView()
                                    .padding(.vertical, 20)
                                Text("Generating medical advice...")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        } else if !treatmentText.isEmpty {
                            Text(treatmentText)
                                .font(.body)
                                .textSelection(.enabled)
                        } else if showError {
                            VStack {
                                Text("Could not generate treatment advice")
                                    .foregroundColor(.red)
                                Button("Try Again") {
                                    Task { await fetchTreatment() }
                                }
                                .padding(.top, 8)
                            }
                        }
                    }
                    .padding()
                    .background(RoundedRectangle(cornerRadius: 15).fill(Color(.systemGray6)))
                }
                .padding()
            }
            .navigationTitle("Analysis Results")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
            .task {
                await fetchTreatment()
            }
        }
    }
    
    private func fetchTreatment() async {
        // Update UI on main thread
        await MainActor.run {
            isLoading = true
            treatmentText = ""
            showError = false
        }
        
        // Get treatment advice
        let advice = await GeminiService.shared.getTreatmentAdvice(
            for: classification.topPrediction.label,
            confidence: classification.topPrediction.confidence * 100
        )
        
        // Update UI on main thread
        await MainActor.run {
            if !advice.isEmpty {
                treatmentText = advice
            } else {
                showError = true
            }
            isLoading = false
        }
    }

    private func informationForCondition(_ condition: String) -> String {
        switch condition.lowercased() {
        case "melanoma":
            return "Melanoma is the most serious type of skin cancer that develops in melanin-producing cells. It can develop anywhere on the body and may appear as a new spot or an existing mole that changes."
        case "eczema":
            return "Eczema (atopic dermatitis) is a condition that makes skin red and itchy. It's common in children but can occur at any age. Symptoms include dry, itchy skin, red to brownish-gray patches, and small raised bumps."
        case "psoriasis":
            return "Psoriasis is a chronic autoimmune condition that causes rapid skin cell buildup. This leads to scaling on the skin's surface, with inflammation and redness around the scales."
        case "acne":
            return "Acne is a skin condition that occurs when hair follicles become plugged with oil and dead skin cells. It causes whiteheads, blackheads, or pimples and is most common among teenagers."
        case "rosacea":
            return "Rosacea is a chronic skin condition that causes redness and visible blood vessels in your face. It may also produce small, red, pus-filled bumps and often affects middle-aged women with fair skin."
        default:
            return "This condition may require medical attention. Consult a dermatologist for proper diagnosis and treatment options. Early detection and treatment are important for managing skin conditions effectively."
        }
    }
}

struct SkinDiseaseClassification: Equatable {
    let image: UIImage?
    let predictions: [Prediction]
    
    var topPrediction: Prediction {
        predictions.max(by: { $0.confidence < $1.confidence }) ?? Prediction(label: "Unknown", confidence: 0)
    }
    
    var sortedPredictions: [Prediction] {
        predictions.sorted { $0.confidence > $1.confidence }
    }
    
    struct Prediction: Identifiable, Equatable {
        let id = UUID()
        let label: String
        let confidence: Double
    }
}

import SwiftUI

struct ContentView: View {
    @StateObject private var classifier = SkinDiseaseClassifier()
    @State private var showImagePicker = false
    @State private var showCamera = false
    @State private var showResults = false
    
    // Luxury color palette
    private let primaryColor = Color(red: 0.15, green: 0.22, blue: 0.33) // Deep navy
    private let accentColor = Color(red: 0.80, green: 0.73, blue: 0.58) // Gold/beige
    private let textColor = Color.white
    
    var body: some View {
        NavigationView {
            ZStack {
                // Existing background (unchanged)
                Image("AppBackground")
                    .resizable()
                    .scaledToFill()
                    .edgesIgnoringSafeArea(.all)
                    .overlay(Color.black.opacity(0.4)) // Slightly darker overlay
                
                VStack(spacing: 30) {
                    Spacer()
                    
                    // Title with luxury font (using system font)
                    Text("DERMA SCAN")
                        .font(.system(size: 36, weight: .light)) // Fixed font declaration
                        .kerning(2) // Letter spacing
                        .foregroundColor(textColor)
                        .padding(.top, 40)
                    
                    // Subtitle
                    Text("AI-Powered Skin Analysis")
                        .font(.system(size: 16, weight: .light)) // Fixed font declaration
                        .foregroundColor(textColor.opacity(0.9))
                        .padding(.bottom, 30)
                    
                    Spacer()
                    
                    // Minimalist action buttons
                    VStack(spacing: 20) {
                        Button(action: { showCamera = true }) {
                            Capsule()
                                .fill(accentColor)
                                .frame(height: 55)
                                .overlay(
                                    Text("CAPTURE IMAGE")
                                        .font(.system(size: 16, weight: .medium)) // Fixed
                                        .foregroundColor(primaryColor)
                                )
                                .padding(.horizontal, 40)
                        }
                        
                        Button(action: { showImagePicker = true }) {
                            Capsule()
                                .stroke(accentColor, lineWidth: 1.5)
                                .frame(height: 55)
                                .overlay(
                                    Text("CHOOSE FROM LIBRARY")
                                        .font(.system(size: 16, weight: .medium)) // Fixed
                                        .foregroundColor(textColor)
                                )
                                .padding(.horizontal, 40)
                        }
                    }
                    
                    Spacer()
                    
                    // In ContentView.swift
                    Button("Test Gemini") {
                        Task {
                            let result = await GeminiService.shared.getTreatmentAdvice(
                                for: "Eczema",
                                confidence: 85.0
                            )
                            print("Gemini Response:", result)
                        }
                    }
                    
                    // Subtle disclaimer
                    Text("Professional medical evaluation recommended")
                        .font(.system(size: 11, weight: .light)) // Fixed font declaration
                        .foregroundColor(textColor.opacity(0.6))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 40)
                        .padding(.bottom, 20)
                }
            }
            .sheet(isPresented: $showImagePicker) {
                ImagePicker(classifier: classifier)
            }
            .sheet(isPresented: $showCamera) {
                CameraView(classifier: classifier)
            }
            .sheet(isPresented: $showResults) {
                if let classification = classifier.classification {
                    ResultsView(classification: classification)
                }
            }
            .onChange(of: classifier.classification) {
                            if classifier.classification != nil {
                                showResults = true
                            }
                        }
                    }
                }
            }

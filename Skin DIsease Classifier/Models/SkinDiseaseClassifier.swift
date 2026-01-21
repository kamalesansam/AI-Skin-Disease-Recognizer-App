//
//  SkinDiseaseClassifier.swift
//  Skin DIsease Classifier
//
//  Created by Sam on 26/06/25.
//
import SwiftUI
import CoreML
import Vision

class SkinDiseaseClassifier: ObservableObject {
    @Published var inputImage: UIImage?
    @Published var classification: SkinDiseaseClassification?
    @Published var isAnalyzing = false
    @Published var errorMessage: String?
    
    private var model: VNCoreMLModel?
    
    init() {
        loadModel()
    }
    
    private func loadModel() {
        // Load the Core ML model
        if let modelURL = Bundle.main.url(forResource: "skin_disease_classifier", withExtension: "mlmodelc") {
            do {
                let mlModel = try MLModel(contentsOf: modelURL)
                model = try VNCoreMLModel(for: mlModel)
            } catch {
                print("Error loading model: \(error)")
                errorMessage = "Failed to load analysis model"
            }
        } else {
            print("Model file not found")
            errorMessage = "Analysis model not found"
        }
    }
    
    func classifyImage() {
        guard let image = inputImage, let model = model else { return }
        
        isAnalyzing = true
        classification = nil
        errorMessage = nil
        
        // Convert UIImage to CIImage
        guard let ciImage = CIImage(image: image) else {
            errorMessage = "Failed to process image"
            isAnalyzing = false
            return
        }
        
        // Create Vision request
        let request = VNCoreMLRequest(model: model) { [weak self] request, error in
            guard let self = self else { return }
            
            DispatchQueue.main.async {
                if let error = error {
                    self.errorMessage = "Analysis failed: \(error.localizedDescription)"
                    self.isAnalyzing = false
                    return
                }
                
                guard let results = request.results as? [VNClassificationObservation] else {
                    self.errorMessage = "Unexpected analysis result"
                    self.isAnalyzing = false
                    return
                }
                
                // Process results
                let predictions = results.map {
                    SkinDiseaseClassification.Prediction(
                        label: $0.identifier,
                        confidence: Double($0.confidence)
              )  }
                
                self.classification = SkinDiseaseClassification(
                    image: self.inputImage,
                    predictions: predictions
                )
                self.isAnalyzing = false
            }
        }
        
        // Run the request
        let handler = VNImageRequestHandler(ciImage: ciImage)
        DispatchQueue.global(qos: .userInitiated).async {
            do {
                try handler.perform([request])
            } catch {
                DispatchQueue.main.async {
                    self.errorMessage = "Analysis failed: \(error.localizedDescription)"
                    self.isAnalyzing = false
                }
            }
        }
    }
    
    func reset() {
        inputImage = nil
        classification = nil
        errorMessage = nil
    }
}

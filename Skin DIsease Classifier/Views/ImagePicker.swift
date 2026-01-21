//
//  ImagePicker.swift
//  Skin DIsease Classifier
//
//  Created by Sam on 26/06/25.
//

import SwiftUI
import PhotosUI

struct ImagePicker: UIViewControllerRepresentable {
    @ObservedObject var classifier: SkinDiseaseClassifier
    @Environment(\.dismiss) var dismiss
    
    func makeUIViewController(context: Context) -> PHPickerViewController {
        var config = PHPickerConfiguration()
        config.filter = .images
        config.selectionLimit = 1
        let picker = PHPickerViewController(configuration: config)
        picker.delegate = context.coordinator
        return picker
    }
    
    func updateUIViewController(_ uiViewController: PHPickerViewController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, PHPickerViewControllerDelegate {
        let parent: ImagePicker
        
        init(_ parent: ImagePicker) {
            self.parent = parent
        }
        
        func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
            picker.dismiss(animated: true)
            
            guard let result = results.first else {
                parent.dismiss()
                return
            }
            
            result.itemProvider.loadObject(ofClass: UIImage.self) { [weak self] reading, error in
                guard let self = self else { return }
                
                if let error = error {
                    print("Error loading image: \(error.localizedDescription)")
                    DispatchQueue.main.async {
                        self.parent.dismiss()
                    }
                    return
                }
                
                guard let image = reading as? UIImage else {
                    DispatchQueue.main.async {
                        self.parent.dismiss()
                    }
                    return
                }
                
                DispatchQueue.main.async {
                    self.parent.classifier.inputImage = image
                    self.parent.classifier.classifyImage()
                    self.parent.dismiss()
                }
            }
        }
    }
}

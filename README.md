# DermVision AI: Skin Disease Recognition & Consultation

DermVision AI is a full-stack iOS application that integrates on-device computer vision with generative AI. It uses a custom-trained Convolutional Neural Network (CNN) to classify 10 types of skin conditions and leverages the Gemini API to provide medically-informed summaries and treatment suggestions.

## Key Features

* **CNN Classification**: On-device inference for 10 distinct skin disease classes.
* **Generative Intelligence**: Real-time integration with the Gemini API for detailed condition summaries and treatment pathways.
* **SwiftUI Interface**: A modern, mobile-first design for seamless photo analysis and result visualization.
* **Full-Stack Implementation**: Bridges local ML processing with cloud-based LLM consultation.

## Tech Stack

* **Frontend**: SwiftUI (iOS 17+)
* **Machine Learning**: CoreML / Custom CNN
* **AI Backend**: Google Gemini API
* **Language**: Swift

## Getting Started

### Prerequisites
* Xcode 15+ 
* A physical iOS device (recommended for camera features)
* A valid Gemini API Key

### Installation and Setup

1. **Clone the repository**:
   ```bash
   git clone [https://github.com/kamalesansam/AI-Skin-Disease-Recognizer-App.git](https://github.com/kamalesansam/AI-Skin-Disease-Recognizer-App.git)
   ```

2. Configure API Key: Open the project in Xcode, navigate to APIConfig.swift, and insert your API key:
   ```bash
   let apiKey = "YOUR_GEMINI_API_KEY_HERE"
   ```
3. Build and Run: Open the .xcodeproj file in Xcode. Select your physical iPhone as the target and press Cmd + R to build and run. Ensure camera permissions are granted.

Disclaimer
This application is for educational purposes and provides information only. It is not a substitute for professional medical advice, diagnosis, or treatment. Always consult a healthcare professional.
   

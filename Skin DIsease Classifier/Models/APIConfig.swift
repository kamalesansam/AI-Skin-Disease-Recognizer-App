import Foundation  // ← Add this import

enum APIConfig {
    static var apiKey: String {
        guard let key = ProcessInfo.processInfo.environment["GEMINI_API_KEY"] else {
            fatalError("""
            [Configuration Error] Gemini API key not found.
            
            How to fix:
            1. In Xcode: Edit Scheme → Run → Environment Variables
            2. Add: GEMINI_API_KEY = your_actual_key_here
            3. OR set via Terminal before running:
               export GEMINI_API_KEY=your_key
               open YourProject.xcodeproj
            """)
        }
        return key
    }
    
    static let baseURL = "https://generativelanguage.googleapis.com/v1beta/models/gemini-pro:generateContent"
}

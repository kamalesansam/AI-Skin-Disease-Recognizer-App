import Foundation

class GeminiService {
    static let shared = GeminiService()
    private let session = URLSession.shared
    
    func getTreatmentAdvice(for condition: String, confidence: Double) async -> String {
        let prompt = """
        As a dermatologist, provide treatment advice for \(condition) with \(String(format: "%.1f", confidence))% confidence.
        Include these sections:
        
        ### Recommended Treatments
        - OTC and prescription options
        
        ### Application
        - Frequency and method
        
        ### Precautions
        - Warnings and side effects
        
        ### When to See a Doctor
        - Red flags and follow-up
        
        Use markdown formatting and be concise.
        """
        
        do {
            print("🚀 Starting request for: \(condition)")
            let request = try createRequest(with: prompt)
            
            // Print request details for debugging
            print("🔗 URL: \(request.url?.absoluteString ?? "invalid")")
            if let body = request.httpBody, let bodyString = String(data: body, encoding: .utf8) {
                print("📦 Request Body:\n\(bodyString)")
            }
            
            let (data, response) = try await session.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                print("❗ Invalid response type")
                return fallbackTreatment(for: condition)
            }
            
            print("🔍 Response Status: \(httpResponse.statusCode)")
            if let responseBody = String(data: data, encoding: .utf8) {
                print("📥 Response Body:\n\(responseBody)")
            }
            
            if httpResponse.statusCode != 200 {
                print("❌ HTTP Error: \(httpResponse.statusCode)")
                return fallbackTreatment(for: condition)
            }
            
            return try parseGeminiResponse(data)
        } catch {
            print("❗ Error: \(error.localizedDescription)")
            return fallbackTreatment(for: condition)
        }
    }
    
    private func createRequest(with prompt: String) throws -> URLRequest {
        // Using the free Gemma 3 1B model
        let baseURL = "https://generativelanguage.googleapis.com/v1beta/models/gemma-3-1b-it:generateContent"
        
        guard let url = URL(string: baseURL) else {
            throw NSError(domain: "InvalidURL", code: 0, userInfo: [NSLocalizedDescriptionKey: "Invalid base URL"])
        }
        
        var components = URLComponents(url: url, resolvingAgainstBaseURL: false)!
        components.queryItems = [URLQueryItem(name: "key", value: APIConfig.apiKey)]
        
        var request = URLRequest(url: components.url!)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 30
        
        // Request structure for Gemma models
        let requestBody: [String: Any] = [
            "contents": [
                "role": "user",
                "parts": [["text": prompt]]
            ],
            "generationConfig": [
                "temperature": 0.7,       // More creative than 0.3
                "topP": 0.95,
                "topK": 64,
                "candidateCount": 1,
                "maxOutputTokens": 1000    // Matches model capabilities
            ]
        ]
        
        request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
        return request
    }
    
    private func parseGeminiResponse(_ data: Data) throws -> String {
        struct GeminiResponse: Codable {
            struct Candidate: Codable {
                struct Content: Codable {
                    struct Part: Codable {
                        let text: String
                    }
                    let parts: [Part]
                }
                let content: Content
            }
            let candidates: [Candidate]
        }
        
        do {
            let response = try JSONDecoder().decode(GeminiResponse.self, from: data)
            
            guard let firstCandidate = response.candidates.first,
                  let firstPart = firstCandidate.content.parts.first else {
                throw NSError(domain: "InvalidResponse", code: 0, userInfo: [NSLocalizedDescriptionKey: "No valid response from API"])
            }
            
            return firstPart.text
        } catch {
            print("❌ Parsing Error: \(error)")
            throw error
        }
    }
    
    private func fallbackTreatment(for condition: String) -> String {
        return """
        ### Recommended Treatments
        - Hydrocortisone 1% cream (apply sparingly)
        - Oral antihistamines for itching
        
        ### Application
        - Apply treatments 2-3 times daily
        - Use fragrance-free moisturizers
        
        ### Precautions
        - Avoid scratching affected areas
        - Watch for signs of infection
        
        ### When to See a Doctor
        - If condition worsens after 1 week
        - If you develop pus or fever
        """
    }
}

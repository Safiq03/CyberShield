import Foundation

enum ScanType: String, CaseIterable, Identifiable {
    case url = "URL"
    case password = "Password"
    case sms = "SMS"
    case screenshot = "Screenshot"
    
    var id: String { self.rawValue }
    
    var icon: String {
        switch self {
        case .url: return "link"
        case .password: return "key.fill"
        case .sms: return "message.fill"
        case .screenshot: return "camera.viewfinder"
        }
    }
}

enum ScanResult: String, Codable {
    case safe = "Safe"
    case suspicious = "Suspicious"
    case dangerous = "Dangerous"
    
    var colorName: String {
        switch self {
        case .safe: return "green"
        case .suspicious: return "orange"
        case .dangerous: return "red"
        }
    }
}

struct SecurityTip: Identifiable, Codable {
    let id: UUID
    let title: String
    let description: String
    let category: String
    let icon: String
}

struct URLAnalysisResult {
    let result: ScanResult
    let reasons: [String]
    let riskScore: Double
}

struct PasswordAnalysisResult {
    let strength: PasswordStrength
    let suggestions: [String]
    let riskScore: Double
}

enum PasswordStrength: String {
    case weak = "Weak"
    case medium = "Medium"
    case strong = "Strong"
    
    var colorName: String {
        switch self {
        case .weak: return "red"
        case .medium: return "orange"
        case .strong: return "green"
        }
    }
}

struct MessageAnalysisResult {
    let result: ScanResult
    let reasons: [String]
    let riskyPhrases: [String]
    let riskScore: Double
}

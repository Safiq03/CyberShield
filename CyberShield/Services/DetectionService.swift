import Foundation

class DetectionService {
    static let shared = DetectionService()
    
    private init() {}
    
    // MARK: - URL Scanning
    func analyzeURL(_ urlString: String) -> URLAnalysisResult {
        var reasons: [String] = []
        var score: Double = 0
        
        guard let url = URL(string: urlString) else {
            return URLAnalysisResult(result: .dangerous, reasons: ["Invalid URL format"], riskScore: 100)
        }
        
        // Check for HTTPS
        if url.scheme != "https" {
            reasons.append("Connection is not encrypted (using http instead of https)")
            score += 30
        }
        
        // Suspicious domains (look-alike)
        let suspiciousKeywords = ["paypal", "google", "apple", "amazon", "bank", "login", "secure", "signin", "update"]
        let host = url.host?.lowercased() ?? ""
        
        for keyword in suspiciousKeywords {
            if host.contains(keyword) && !host.contains("\(keyword).com") && !host.contains("\(keyword).net") {
                reasons.append("Use of trusted brand keyword in an unusual domain")
                score += 40
            }
        }
        
        // Detect long/random strings
        if host.count > 30 {
            reasons.append("Unusually long domain name")
            score += 20
        }
        
        // Punycode check (homograph attack)
        if host.contains("xn--") {
            reasons.append("Detected potential homograph attack (Punycode used)")
            score += 50
        }
        
        // Shortened URLs
        let shorteners = ["bit.ly", "tinyurl.com", "t.co", "goo.gl"]
        if shorteners.contains(where: { host.contains($0) }) {
            reasons.append("Uses a known link shortener which can hide the final destination")
            score += 15
        }
        
        let result: ScanResult
        if score >= 60 {
            result = .dangerous
        } else if score >= 20 {
            result = .suspicious
        } else {
            result = .safe
        }
        
        return URLAnalysisResult(result: result, reasons: reasons.isEmpty ? ["No obvious threats detected"] : reasons, riskScore: min(score, 100))
    }
    
    // MARK: - Password Checking
    func checkPasswordStrength(_ password: String) -> PasswordAnalysisResult {
        var suggestions: [String] = []
        var score: Double = 0
        
        if password.count < 8 {
            suggestions.append("Increase password length to at least 12 characters")
            score += 10
        } else if password.count >= 12 {
            score += 40
        } else {
            score += 25
        }
        
        let hasUppercase = password.range(of: "[A-Z]", options: .regularExpression) != nil
        let hasLowercase = password.range(of: "[a-z]", options: .regularExpression) != nil
        let hasDigit = password.range(of: "[0-9]", options: .regularExpression) != nil
        let hasSymbol = password.range(of: "[!@#$%^&*(),.?\":{}|<>]", options: .regularExpression) != nil
        
        if !hasUppercase { suggestions.append("Add uppercase letters"); score += 0 } else { score += 15 }
        if !hasLowercase { suggestions.append("Add lowercase letters"); score += 0 } else { score += 15 }
        if !hasDigit { suggestions.append("Add numbers"); score += 0 } else { score += 15 }
        if !hasSymbol { suggestions.append("Add special characters (!@#$ etc.)"); score += 0 } else { score += 15 }
        
        let strength: PasswordStrength
        if score >= 80 {
            strength = .strong
        } else if score >= 50 {
            strength = .medium
        } else {
            strength = .weak
        }
        
        return PasswordAnalysisResult(strength: strength, suggestions: suggestions.isEmpty ? ["Great password!"] : suggestions, riskScore: score)
    }
    
    // MARK: - Scam Message Detection
    func analyzeMessage(_ text: String) -> MessageAnalysisResult {
        let lowerText = text.lowercased()
        var reasons: [String] = []
        var riskyPhrases: [String] = []
        var score: Double = 0
        
        let urgentkeywords = ["act now", "urgent", "immediately", "limited time", "suspended", "locked", "unauthorized", "verify your account"]
        let financialKeywords = ["prize", "won", "gift card", "refund", "lottery", "claim", "money", "transaction", "bank", "inherited"]
        let personalInfoKeywords = ["ssn", "social security", "password", "credit card", "otp", "pin", "address"]
        
        for keyword in urgentkeywords {
            if lowerText.contains(keyword) {
                riskyPhrases.append(keyword)
                score += 15
            }
        }
        
        if !riskyPhrases.isEmpty {
            reasons.append("Urgent language used to create pressure")
        }
        
        var foundFinancial = false
        for keyword in financialKeywords {
            if lowerText.contains(keyword) {
                riskyPhrases.append(keyword)
                foundFinancial = true
                score += 10
            }
        }
        if foundFinancial {
            reasons.append("Mentions of financial rewards or account status")
        }
        
        var foundPersonal = false
        for keyword in personalInfoKeywords {
            if lowerText.contains(keyword) {
                riskyPhrases.append(keyword)
                foundPersonal = true
                score += 20
            }
        }
        if foundPersonal {
            reasons.append("Requests personal or sensitive information")
        }
        
        if lowerText.contains("http") || lowerText.contains("bit.ly") || lowerText.contains(".com") {
            reasons.append("Contains links - be careful before clicking")
            score += 15
        }
        
        let result: ScanResult
        if score >= 50 {
            result = .dangerous
        } else if score >= 20 {
            result = .suspicious
        } else {
            result = .safe
        }
        
        return MessageAnalysisResult(result: result, reasons: reasons.isEmpty ? ["No obvious scam patterns detected"] : reasons, riskyPhrases: riskyPhrases, riskScore: min(score, 100))
    }
}

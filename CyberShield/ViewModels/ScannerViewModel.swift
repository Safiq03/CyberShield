import Foundation
import CoreData
import SwiftUI
import Combine

class ScannerViewModel: ObservableObject {
    @Published var inputText: String = ""
    @Published var urlResult: URLAnalysisResult?
    @Published var passwordResult: PasswordAnalysisResult?
    @Published var messageResult: MessageAnalysisResult?
    @Published var isScanning: Bool = false
    
    private let context = PersistenceController.shared.container.viewContext
    
    // MARK: - URL Scanning
    func scanURL() {
        guard !inputText.isEmpty else { return }
        isScanning = true
        
        // Simulate network delay for smooth UI
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            let result = DetectionService.shared.analyzeURL(self.inputText)
            self.urlResult = result
            self.saveScan(type: .url, content: self.inputText, result: result.result, riskScore: result.riskScore, details: result.reasons.joined(separator: "\n"))
            self.isScanning = false
        }
    }
    
    // MARK: - Password Checking
    func checkPassword() {
        guard !inputText.isEmpty else { return }
        let result = DetectionService.shared.checkPasswordStrength(inputText)
        self.passwordResult = result
        // We don't save passwords to history for security reasons
    }
    
    // MARK: - Message Scanning
    func scanMessage() {
        guard !inputText.isEmpty else { return }
        isScanning = true
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
            let result = DetectionService.shared.analyzeMessage(self.inputText)
            self.messageResult = result
            self.saveScan(type: .sms, content: self.inputText, result: result.result, riskScore: result.riskScore, details: result.reasons.joined(separator: "\n"))
            self.isScanning = false
        }
    }
    
    // MARK: - Core Data Persistence
    private func saveScan(type: ScanType, content: String, result: ScanResult, riskScore: Double, details: String) {
        let newScan = ScanHistory(context: context)
        newScan.id = UUID()
        newScan.timestamp = Date()
        newScan.type = type.rawValue
        // Limit content length stored in history
        newScan.content = content.count > 100 ? String(content.prefix(100)) + "..." : content
        newScan.result = result.rawValue
        newScan.riskScore = riskScore
        newScan.details = details
        
        do {
            try context.save()
        } catch {
            print("Error saving scan: \(error)")
        }
    }
    
    func reset() {
        inputText = ""
        urlResult = nil
        passwordResult = nil
        messageResult = nil
        isScanning = false
    }
}

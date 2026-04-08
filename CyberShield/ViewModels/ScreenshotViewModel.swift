import Foundation
import UIKit
import CoreData
import SwiftUI
import Combine

class ScreenshotViewModel: ObservableObject {
    @Published var selectedImage: UIImage?
    @Published var extractedText: String = ""
    @Published var analysisResult: MessageAnalysisResult?
    @Published var isProcessing: Bool = false
    
    private let context = PersistenceController.shared.container.viewContext
    
    func processImage(_ image: UIImage) {
        self.selectedImage = image
        self.isProcessing = true
        self.extractedText = ""
        self.analysisResult = nil
        
        OCRService.shared.extractText(from: image) { [weak self] text in
            DispatchQueue.main.async {
                guard let self = self else { return }
                if let text = text, !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    self.extractedText = text
                    self.analyzeExtractedText(text)
                } else {
                    self.extractedText = "No readable text found in the image."
                    self.isProcessing = false
                }
            }
        }
    }
    
    private func analyzeExtractedText(_ text: String) {
        let result = DetectionService.shared.analyzeMessage(text)
        self.analysisResult = result
        self.isProcessing = false
        
        // Save to history
        let newScan = ScanHistory(context: context)
        newScan.id = UUID()
        newScan.timestamp = Date()
        newScan.type = ScanType.screenshot.rawValue
        newScan.content = "Text extracted from screenshot"
        newScan.result = result.result.rawValue
        newScan.riskScore = result.riskScore
        newScan.details = result.reasons.joined(separator: "\n")
        
        do {
            try context.save()
        } catch {
            print("Error saving history: \(error)")
        }
    }
    
    func reset() {
        selectedImage = nil
        extractedText = ""
        analysisResult = nil
        isProcessing = false
    }
}

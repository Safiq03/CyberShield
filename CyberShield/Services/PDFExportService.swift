import Foundation
import PDFKit
import SwiftUI

class PDFExportService {
    static let shared = PDFExportService()
    
    private init() {}
    
    func generateReport(scans: [ScanHistory]) -> Data? {
        let pdfMetaData = [
            kCGPDFContextCreator: "CyberShield",
            kCGPDFContextAuthor: "CyberShield App",
            kCGPDFContextTitle: "Security Scan Report"
        ]
        let format = UIGraphicsPDFRendererFormat()
        format.documentInfo = pdfMetaData as [String: Any]
        
        let pageWidth = 8.5 * 72.0
        let pageHeight = 11.0 * 72.0
        let pageRect = CGRect(x: 0, y: 0, width: pageWidth, height: pageHeight)
        
        let renderer = UIGraphicsPDFRenderer(bounds: pageRect, format: format)
        
        let data = renderer.pdfData { (context) in
            context.beginPage()
            
            let titleAttributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.boldSystemFont(ofSize: 24)
            ]
            let title = "CyberShield Security Report"
            title.draw(at: CGPoint(x: 50, y: 50), withAttributes: titleAttributes)
            
            let dateTitle = "Generated on: \(Date().formatted())"
            dateTitle.draw(at: CGPoint(x: 50, y: 85), withAttributes: [.font: UIFont.systemFont(ofSize: 12), .foregroundColor: UIColor.secondaryLabel])
            
            var currentY: CGFloat = 130
            
            for scan in scans.prefix(20) {
                if currentY > pageHeight - 100 {
                    context.beginPage()
                    currentY = 50
                }
                
                let type = "Type: \(scan.type ?? "Unknown")"
                type.draw(at: CGPoint(x: 50, y: currentY), withAttributes: [.font: UIFont.boldSystemFont(ofSize: 14)])
                
                let result = "Result: \(scan.result ?? "Unknown")"
                result.draw(at: CGPoint(x: 350, y: currentY), withAttributes: [.font: UIFont.boldSystemFont(ofSize: 14), .foregroundColor: scan.result == "Safe" ? UIColor.green : UIColor.red])
                
                currentY += 20
                let content = "Content: \(scan.content ?? "")"
                content.draw(at: CGPoint(x: 50, y: currentY), withAttributes: [.font: UIFont.systemFont(ofSize: 12)])
                
                currentY += 20
                if let details = scan.details {
                    let detailsStr = "Details: \(details)"
                    detailsStr.draw(in: CGRect(x: 50, y: currentY, width: pageWidth - 100, height: 100), withAttributes: [.font: UIFont.italicSystemFont(ofSize: 10)])
                    currentY += 40
                }
                
                currentY += 20
                let separator = "---------------------------------------------------------"
                separator.draw(at: CGPoint(x: 50, y: currentY), withAttributes: [.font: UIFont.systemFont(ofSize: 10)])
                currentY += 20
            }
        }
        
        return data
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let activityItems: [Any]
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: activityItems, applicationActivities: nil)
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

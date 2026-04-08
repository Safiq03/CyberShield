import SwiftUI

struct ScamDetectorView: View {
    @StateObject private var viewModel = ScannerViewModel()
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        ZStack {
            AppBackground()
            
            VStack(spacing: 20) {
                HStack {
                    Button(action: { presentationMode.wrappedValue.dismiss() }) {
                        Image(systemName: "chevron.left")
                            .font(.title3)
                            .foregroundColor(.primary)
                    }
                    Spacer()
                    Text("Scam Detector")
                        .font(.headline)
                    Spacer()
                    Color.clear.frame(width: 20)
                }
                .padding()
                
                ScrollView {
                    VStack(spacing: 25) {
                        Image(systemName: "message.badge.filled.fill")
                            .font(.system(size: 80))
                            .foregroundColor(.orange)
                            .padding(.top)
                        
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Paste SMS or Email text")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                            
                            TextEditor(text: $viewModel.inputText)
                                .frame(height: 150)
                                .padding(8)
                                .background(Color(.tertiarySystemBackground))
                                .cornerRadius(12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                                )
                        }
                        .padding(.horizontal)
                        
                        PrimaryButton(title: viewModel.isScanning ? "Analyzing..." : "Check for Scams", icon: "shield.and.key.fill") {
                            viewModel.scanMessage()
                        }
                        .disabled(viewModel.inputText.isEmpty || viewModel.isScanning)
                        .padding(.horizontal)
                        
                        if let result = viewModel.messageResult {
                            VStack(spacing: 20) {
                                RiskIndicator(result: result.result)
                                
                                if !result.riskyPhrases.isEmpty {
                                    VStack(alignment: .leading, spacing: 8) {
                                        Text("Risky Phrases Detected")
                                            .font(.caption)
                                            .fontWeight(.bold)
                                            .foregroundColor(.secondary)
                                        
                                        FlowLayout(items: result.riskyPhrases) { phrase in
                                            Text(phrase)
                                                .font(.caption)
                                                .padding(.horizontal, 10)
                                                .padding(.vertical, 5)
                                                .background(Color.red.opacity(0.1))
                                                .foregroundColor(.red)
                                                .cornerRadius(8)
                                        }
                                    }
                                    .padding(.horizontal)
                                }
                                
                                VStack(alignment: .leading, spacing: 15) {
                                    Text("Detection Reasons")
                                        .font(.headline)
                                    
                                    ForEach(result.reasons, id: \.self) { reason in
                                        HStack(alignment: .top, spacing: 10) {
                                            Image(systemName: "exclamationmark.triangle.fill")
                                                .foregroundColor(.orange)
                                            Text(reason)
                                                .font(.subheadline)
                                        }
                                    }
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding()
                                .background(Color(.tertiarySystemBackground))
                                .cornerRadius(16)
                            }
                            .padding(.horizontal)
                        }
                    }
                }
            }
        }
        .navigationBarHidden(true)
    }
}

// Helper for wrapping keywords
struct FlowLayout<T: Hashable, Content: View>: View {
    let items: [T]
    let content: (T) -> Content
    
    var body: some View {
        var width = CGFloat.zero
        var height = CGFloat.zero
        
        return GeometryReader { geo in
            ZStack(alignment: .topLeading) {
                ForEach(items, id: \.self) { item in
                    content(item)
                        .padding([.horizontal, .vertical], 4)
                        .alignmentGuide(.leading, computeValue: { d in
                            if (abs(width - d.width) > geo.size.width) {
                                width = 0
                                height -= d.height
                            }
                            let result = width
                            if item == items.last {
                                width = 0
                            } else {
                                width -= d.width
                            }
                            return result
                        })
                        .alignmentGuide(.top, computeValue: { d in
                            let result = height
                            if item == items.last {
                                height = 0
                            }
                            return result
                        })
                }
            }
        }
        .frame(height: 80) // Approximate height
    }
}

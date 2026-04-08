import SwiftUI

struct URLScannerView: View {
    @StateObject private var viewModel = ScannerViewModel()
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        ZStack {
            AppBackground()
            
            VStack(spacing: 20) {
                // Header
                HStack {
                    Button(action: { presentationMode.wrappedValue.dismiss() }) {
                        Image(systemName: "chevron.left")
                            .font(.title3)
                            .foregroundColor(.primary)
                    }
                    Spacer()
                    Text("Phishing Link Scanner")
                        .font(.headline)
                    Spacer()
                    Color.clear.frame(width: 20)
                }
                .padding()
                
                ScrollView {
                    VStack(spacing: 25) {
                        Image(systemName: "link.badge.plus")
                            .font(.system(size: 80))
                            .foregroundColor(.blue)
                            .padding(.top)
                        
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Enter URL to analyze")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                            
                            TextField("https://example.com", text: $viewModel.inputText)
                                .padding()
                                .background(Color(.tertiarySystemBackground))
                                .cornerRadius(12)
                                .autocapitalization(.none)
                                .disableAutocorrection(true)
                                .keyboardType(.URL)
                        }
                        .padding(.horizontal)
                        
                        PrimaryButton(title: viewModel.isScanning ? "Scanning..." : "Analyze URL", icon: "magnifyingglass") {
                            viewModel.scanURL()
                        }
                        .disabled(viewModel.inputText.isEmpty || viewModel.isScanning)
                        .padding(.horizontal)
                        
                        if viewModel.isScanning {
                            ProgressView()
                                .padding()
                        }
                        
                        if let result = viewModel.urlResult {
                            VStack(spacing: 20) {
                                RiskIndicator(result: result.result)
                                
                                VStack(alignment: .leading, spacing: 15) {
                                    Text("Analysis Results")
                                        .font(.headline)
                                    
                                    ForEach(result.reasons, id: \.self) { reason in
                                        HStack(alignment: .top, spacing: 10) {
                                            Image(systemName: "info.circle")
                                                .foregroundColor(.blue)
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
                            .transition(.move(edge: .bottom).combined(with: .opacity))
                        }
                    }
                }
            }
        }
        .navigationBarHidden(true)
    }
}

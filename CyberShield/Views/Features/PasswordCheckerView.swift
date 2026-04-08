import SwiftUI

struct PasswordCheckerView: View {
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
                    Text("Password Strength")
                        .font(.headline)
                    Spacer()
                    Color.clear.frame(width: 20)
                }
                .padding()
                
                ScrollView {
                    VStack(spacing: 25) {
                        Image(systemName: "key.fill")
                            .font(.system(size: 80))
                            .foregroundColor(.green)
                            .padding(.top)
                        
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Test your password")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                            
                            SecureField("Enter password", text: $viewModel.inputText)
                                .padding()
                                .background(Color(.tertiarySystemBackground))
                                .cornerRadius(12)
                        }
                        .padding(.horizontal)
                        
                        PrimaryButton(title: "Check Strength", icon: "shield.righthalf.fill") {
                            viewModel.checkPassword()
                        }
                        .disabled(viewModel.inputText.isEmpty)
                        .padding(.horizontal)
                        
                        if let result = viewModel.passwordResult {
                            VStack(spacing: 20) {
                                HStack {
                                    Text(result.strength.rawValue.uppercased())
                                        .font(.title2)
                                        .fontWeight(.bold)
                                        .foregroundColor(strengthColor(result.strength))
                                }
                                
                                ProgressView(value: result.riskScore, total: 100)
                                    .accentColor(strengthColor(result.strength))
                                    .scaleEffect(x: 1, y: 2, anchor: .center)
                                    .padding(.horizontal)
                                
                                VStack(alignment: .leading, spacing: 15) {
                                    Text("How to improve:")
                                        .font(.headline)
                                    
                                    ForEach(result.suggestions, id: \.self) { suggestion in
                                        HStack(alignment: .top, spacing: 10) {
                                            Image(systemName: "checkmark.circle.fill")
                                                .foregroundColor(.green)
                                            Text(suggestion)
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
    
    func strengthColor(_ strength: PasswordStrength) -> Color {
        switch strength {
        case .weak: return .red
        case .medium: return .orange
        case .strong: return .green
        }
    }
}

import SwiftUI

struct OnboardingView: View {
    @Binding var isOnboardingDone: Bool
    @State private var currentPage = 0
    
    let pages = [
        OnboardingPage(title: "Identify Threats", description: "Detect phishing URLs, suspicious messages, and risky screenshots instantly.", icon: "shield.checkerboard", color: .blue),
        OnboardingPage(title: "Secure Passwords", description: "Analyze your password strength with our advanced local-only rule engine.", icon: "key.fill", color: .green),
        OnboardingPage(title: "Total Privacy", description: "All scans happen locally on your device. No data ever leaves your phone.", icon: "lock.shield.fill", color: .purple)
    ]
    
    var body: some View {
        ZStack {
            AppBackground()
            
            VStack {
                HStack {
                    Spacer()
                    Button("Skip") {
                        isOnboardingDone = true
                    }
                    .foregroundColor(.secondary)
                    .padding()
                }
                
                TabView(selection: $currentPage) {
                    ForEach(0..<pages.count, id: \.self) { index in
                        VStack(spacing: 30) {
                            Image(systemName: pages[index].icon)
                                .font(.system(size: 100))
                                .foregroundColor(pages[index].color)
                                .padding(.top, 40)
                            
                            VStack(spacing: 15) {
                                Text(pages[index].title)
                                    .font(.title)
                                    .fontWeight(.bold)
                                
                                Text(pages[index].description)
                                    .font(.body)
                                    .foregroundColor(.secondary)
                                    .multilineTextAlignment(.center)
                                    .padding(.horizontal, 40)
                            }
                            
                            Spacer()
                        }
                        .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .always))
                
                Spacer()
                
                PrimaryButton(title: currentPage == pages.count - 1 ? "Get Started" : "Continue", icon: nil) {
                    if currentPage < pages.count - 1 {
                        withAnimation {
                            currentPage += 1
                        }
                    } else {
                        isOnboardingDone = true
                    }
                }
                .padding(40)
            }
        }
    }
}

struct OnboardingPage {
    let title: String
    let description: String
    let icon: String
    let color: Color
}

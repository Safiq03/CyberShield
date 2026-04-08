import SwiftUI

struct DashboardView: View {
    @StateObject private var viewModel = DashboardViewModel()
    @State private var showingURLScanner = false
    @State private var showingPasswordChecker = false
    @State private var showingMessageDetector = false
    @State private var showingScreenshotScanner = false
    
    var body: some View {
        NavigationView {
            ZStack {
                AppBackground()
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 25) {
                        // Header & Security Score
                        HStack {
                            VStack(alignment: .leading) {
                                Text("Your Security")
                                    .font(.title)
                                    .fontWeight(.bold)
                                Text("Last scan check: Just now")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                            Spacer()
                            ScoreIndicator(score: viewModel.securityScore)
                        }
                        .padding(.horizontal)
                        
                        // Daily Tip
                        if let tip = viewModel.dailyTip {
                            VStack(alignment: .leading) {
                                Text("Tip of the Day")
                                    .font(.headline)
                                    .padding(.horizontal)
                                TipCard(tip: tip)
                                    .padding(.horizontal)
                            }
                        }
                        
                        // Tools Grid
                        VStack(alignment: .leading) {
                            Text("Security Tools")
                                .font(.headline)
                                .padding(.horizontal)
                            
                            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 15) {
                                NavigationLink(destination: URLScannerView()) {
                                    FeatureCard(title: "URL Scanner", subtitle: "Detect phising links", icon: "link", color: .blue)
                                }
                                NavigationLink(destination: PasswordCheckerView()) {
                                    FeatureCard(title: "Passwords", subtitle: "Check strength", icon: "key.fill", color: .green)
                                }
                                NavigationLink(destination: ScamDetectorView()) {
                                    FeatureCard(title: "Scam Detector", subtitle: "Analyze messages", icon: "message.fill", color: .orange)
                                }
                                NavigationLink(destination: ScreenshotScannerView()) {
                                    FeatureCard(title: "Screenshot", subtitle: "OCR & Analyze", icon: "camera.viewfinder", color: .purple)
                                }
                            }
                            .padding(.horizontal)
                        }
                        
                        // Recent Scans
                        VStack(alignment: .leading) {
                            HStack {
                                Text("Recent Activity")
                                    .font(.headline)
                                Spacer()
                                NavigationLink(destination: HistoryView()) {
                                    Text("View All")
                                        .font(.caption)
                                        .foregroundColor(.blue)
                                }
                            }
                            .padding(.horizontal)
                            
                            if viewModel.recentScans.isEmpty {
                                Text("No recent scans yet")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                    .frame(maxWidth: .infinity, alignment: .center)
                                    .padding(.vertical, 20)
                            } else {
                                ForEach(viewModel.recentScans) { scan in
                                    ScanResultRow(scan: scan)
                                }
                                .padding(.horizontal)
                            }
                        }
                    }
                    .padding(.vertical)
                }
            }
            .navigationTitle("CyberShield")
            .navigationBarHidden(true)
        }
        .onAppear {
            viewModel.fetchRecentScans()
            viewModel.calculateSecurityScore()
        }
    }
}

struct ScoreIndicator: View {
    let score: Double
    
    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.gray.opacity(0.1), lineWidth: 8)
                .frame(width: 80, height: 80)
            
            Circle()
                .trim(from: 0, to: score / 100)
                .stroke(scoreColor, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                .frame(width: 80, height: 80)
                .rotationEffect(.degrees(-90))
            
            VStack(spacing: 0) {
                Text("\(Int(score))")
                    .font(.title2)
                    .fontWeight(.bold)
                Text("Score")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
    }
    
    var scoreColor: Color {
        if score > 80 { return .green }
        if score > 50 { return .orange }
        return .red
    }
}

struct ScanResultRow: View {
    let scan: ScanHistory
    
    var body: some View {
        HStack(spacing: 15) {
            Image(systemName: iconName)
                .foregroundColor(color)
                .frame(width: 40, height: 40)
                .background(color.opacity(0.1))
                .cornerRadius(10)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(scan.type ?? "Unknown")
                    .font(.system(size: 16, weight: .semibold))
                Text(scan.content ?? "")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(1)
            }
            
            Spacer()
            
            Text(scan.result ?? "")
                .font(.caption)
                .fontWeight(.bold)
                .foregroundColor(color)
        }
        .padding()
        .background(Color(.tertiarySystemBackground))
        .cornerRadius(12)
    }
    
    var color: Color {
        switch scan.result {
        case "Safe": return .green
        case "Suspicious": return .orange
        case "Dangerous": return .red
        default: return .gray
        }
    }
    
    var iconName: String {
        switch scan.type {
        case "URL": return "link"
        case "Password": return "key.fill"
        case "SMS": return "message.fill"
        case "Screenshot": return "camera.viewfinder"
        default: return "shield"
        }
    }
}

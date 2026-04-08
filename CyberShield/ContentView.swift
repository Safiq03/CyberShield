import SwiftUI
import CoreData

struct ContentView: View {
    @AppStorage("isOnboardingDone") var isOnboardingDone = false
    @State private var isUnlocked = false
    @State private var showingAuthError = false
    @State private var authErrorMessage = ""

    var body: some View {
        Group {
            if !isOnboardingDone {
                OnboardingView(isOnboardingDone: $isOnboardingDone)
            } else if isUnlocked {
                MainTabView()
            } else {
                VStack(spacing: 30) {
                    Image(systemName: "shield.fill")
                        .font(.system(size: 80))
                        .foregroundColor(.blue)
                    
                    Text("CyberShield Locked")
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    Button(action: authenticate) {
                        HStack {
                            Image(systemName: "faceid")
                            Text("Unlock with Face ID")
                        }
                        .fontWeight(.bold)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                    }
                    
                    if showingAuthError {
                        Text(authErrorMessage)
                            .font(.caption)
                            .foregroundColor(.red)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(AppBackground())
                .onAppear(perform: authenticate)
            }
        }
    }
    
    func authenticate() {
        SecurityService.shared.authenticateUser { success, error in
            if success {
                withAnimation {
                    isUnlocked = true
                }
            } else {
                authErrorMessage = error?.localizedDescription ?? "Authentication failed"
                showingAuthError = true
            }
        }
    }
}

struct MainTabView: View {
    var body: some View {
        TabView {
            DashboardView()
                .tabItem {
                    Label("Dashboard", systemImage: "house.fill")
                }
            
            HistoryView()
                .tabItem {
                    Label("History", systemImage: "clock.fill")
                }
            
            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
        }
    }
}

struct SettingsView: View {
    var body: some View {
        NavigationView {
            List {
                Section(header: Text("Privacy")) {
                    HStack {
                        Image(systemName: "lock.shield.fill")
                            .foregroundColor(.blue)
                        Text("Local Processing Only")
                        Spacer()
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.green)
                    }
                }
                
                Section(header: Text("About")) {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text("1.0.0")
                            .foregroundColor(.secondary)
                    }
                }
            }
            .navigationTitle("Settings")
        }
    }
}

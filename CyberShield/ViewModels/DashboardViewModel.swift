import Foundation
import CoreData
import Combine

class DashboardViewModel: ObservableObject {
    @Published var recentScans: [ScanHistory] = []
    @Published var securityScore: Double = 0
    @Published var dailyTip: SecurityTip?
    
    private let context = PersistenceController.shared.container.viewContext
    
    init() {
        fetchRecentScans()
        loadDailyTip()
        calculateSecurityScore()
    }
    
    func fetchRecentScans() {
        let request: NSFetchRequest<ScanHistory> = ScanHistory.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \ScanHistory.timestamp, ascending: false)]
        request.fetchLimit = 5
        
        do {
            recentScans = try context.fetch(request)
        } catch {
            print("Error fetching scans: \(error)")
        }
    }
    
    func calculateSecurityScore() {
        // Simple logic: Base 100, deduct for each dangerous scan in history
        let request: NSFetchRequest<ScanHistory> = ScanHistory.fetchRequest()
        
        do {
            let scans = try context.fetch(request)
            if scans.isEmpty {
                securityScore = 100
                return
            }
            
            let dangerousCount = scans.filter { $0.result == "Dangerous" }.count
            let suspiciousCount = scans.filter { $0.result == "Suspicious" }.count
            
            let score = 100 - (Double(dangerousCount) * 10) - (Double(suspiciousCount) * 5)
            securityScore = max(0, min(100, score))
        } catch {
            securityScore = 0
        }
    }
    
    func loadDailyTip() {
        let tips = [
            SecurityTip(id: UUID(), title: "Enable 2FA", description: "Two-factor authentication adds an extra layer of security to your accounts.", category: "Account", icon: "shield.text.badge.checkmark"),
            SecurityTip(id: UUID(), title: "Avoid Public Wi-Fi", description: "Public Wi-Fi networks can be unsecure. Use a VPN or your mobile data for sensitive tasks.", category: "Network", icon: "wifi.slash"),
            SecurityTip(id: UUID(), title: "Update Regularly", description: "Keep your apps and OS updated to stay protected against the latest threats.", category: "System", icon: "arrow.clockwise"),
            SecurityTip(id: UUID(), title: "Check Links", description: "Hover over or long-press links to see the actual destination URL before clicking.", category: "Web", icon: "link"),
            SecurityTip(id: UUID(), title: "Unique Passwords", description: "Never reuse the same password across multiple websites.", category: "Password", icon: "key.fill")
        ]
        
        // Pick one based on day of the year
        let dayOfYear = Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 0
        dailyTip = tips[dayOfYear % tips.count]
    }
}

import SwiftUI
import CoreData

@main
struct CyberShieldApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            SplashView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
                .preferredColorScheme(.dark) // Force dark mode for premium look or remove for system support
        }
    }
}

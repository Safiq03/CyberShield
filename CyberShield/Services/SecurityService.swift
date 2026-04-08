import Foundation
import LocalAuthentication

class SecurityService {
    static let shared = SecurityService()
    
    private init() {}
    
    func authenticateUser(completion: @escaping (Bool, Error?) -> Void) {
        let context = LAContext()
        var error: NSError?
        
        if context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) {
            let reason = "Unlock CyberShield to access your security tools."
            
            context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: reason) { success, authenticationError in
                DispatchQueue.main.async {
                    completion(success, authenticationError)
                }
            }
        } else {
            // Fallback to passcode or handle no biometrics
            completion(false, error)
        }
    }
}

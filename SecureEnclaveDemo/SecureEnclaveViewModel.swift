import SwiftUI
import LocalAuthentication

@MainActor
class SecureEnclaveViewModel: ObservableObject {
    @Published var isSecureEnclaveAvailable: Bool = false
    @Published var biometricType: String = "Unknown"
    @Published var hasKey: Bool = false
    @Published var showAlert: Bool = false
    @Published var alertMessage: String = ""
    
    private let secureEnclaveManager = SecureEnclaveManager()
    private let biometricManager = BiometricAuthManager()
    
    init() {
        checkDeviceCapabilities()
    }
    
    func checkDeviceCapabilities() {
        isSecureEnclaveAvailable = secureEnclaveManager.isSecureEnclaveAvailable()
        biometricType = biometricManager.biometricType.description
        checkKeyPresence()
    }
    
    func checkKeyPresence() {
        do {
            _ = try secureEnclaveManager.getPrivateKey()
            hasKey = true
        } catch {
            hasKey = false
        }
    }
    
    func generateKey(requiresBiometry: Bool) async {
        do {
            try secureEnclaveManager.generateKey(requiresBiometry: requiresBiometry)
            checkKeyPresence()
            alertMessage = "Key generated successfully"
            showAlert = true
        } catch {
            alertMessage = "Failed to generate key: \(error.localizedDescription)"
            showAlert = true
        }
    }
    
    func deleteKey() {
        secureEnclaveManager.deleteKey()
        checkKeyPresence()
        alertMessage = "Key deleted"
        showAlert = true
    }
}
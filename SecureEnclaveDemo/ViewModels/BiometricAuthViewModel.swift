import SwiftUI
import LocalAuthentication

@MainActor
class BiometricAuthViewModel: ObservableObject {
    @Published var biometricType: String = "Unknown"
    @Published var biometricIcon: String = "faceid"
    @Published var isBiometricAvailable: Bool = false
    @Published var lastAuthResult: String = "Not tested"
    @Published var authDetails: String = ""
    @Published var authSuccess: Bool = false
    
    private let biometricManager = BiometricAuthManager()
    
    init() {
        checkBiometricStatus()
    }
    
    private func checkBiometricStatus() {
        let type = biometricManager.biometricType
        biometricType = type.description
        isBiometricAvailable = biometricManager.canUseBiometrics()
        
        switch type {
        case .faceID:
            biometricIcon = "faceid"
        case .touchID:
            biometricIcon = "touchid"
        case .none:
            biometricIcon = "xmark.circle"
        }
    }
    
    func authenticateWithBiometrics() async {
        authDetails = ""
        
        do {
            try await biometricManager.authenticateUser(
                reason: "Authenticate to test biometric security",
                fallbackTitle: "Enter Device Passcode"
            )
            
            authSuccess = true
            lastAuthResult = "Success"
            authDetails = "User authenticated successfully with \(biometricType)"
        } catch let error as BiometricAuthManager.AuthenticationError {
            authSuccess = false
            lastAuthResult = "Failed"
            authDetails = error.localizedDescription
        } catch {
            authSuccess = false
            lastAuthResult = "Failed"
            authDetails = "Unknown error: \(error.localizedDescription)"
        }
    }
    
    func authenticateWithPasscode() async {
        authDetails = ""
        
        do {
            try await biometricManager.authenticateWithPasscode(
                reason: "Enter passcode to access secure features"
            )
            
            authSuccess = true
            lastAuthResult = "Success"
            authDetails = "User authenticated successfully with passcode"
        } catch let error as BiometricAuthManager.AuthenticationError {
            authSuccess = false
            lastAuthResult = "Failed"
            authDetails = error.localizedDescription
        } catch {
            authSuccess = false
            lastAuthResult = "Failed"
            authDetails = "Unknown error: \(error.localizedDescription)"
        }
    }
    
    func authenticateDeviceOwner() async {
        authDetails = ""
        
        do {
            try await biometricManager.evaluateDeviceOwnerAuthentication()
            
            authSuccess = true
            lastAuthResult = "Success"
            authDetails = "Device owner authenticated successfully"
        } catch let error as BiometricAuthManager.AuthenticationError {
            authSuccess = false
            lastAuthResult = "Failed"
            authDetails = error.localizedDescription
        } catch {
            authSuccess = false
            lastAuthResult = "Failed"
            authDetails = "Unknown error: \(error.localizedDescription)"
        }
    }
}
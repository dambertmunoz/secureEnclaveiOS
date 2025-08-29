import Foundation
import LocalAuthentication

class BiometricAuthManager {
    
    private let context = LAContext()
    
    enum BiometricType {
        case none
        case touchID
        case faceID
        
        var description: String {
            switch self {
            case .none:
                return "Biometric authentication not available"
            case .touchID:
                return "Touch ID"
            case .faceID:
                return "Face ID"
            }
        }
    }
    
    enum AuthenticationError: Error {
        case biometryNotAvailable
        case biometryNotEnrolled
        case biometryLockout
        case userCancel
        case userFallback
        case systemCancel
        case passcodeNotSet
        case authenticationFailed
        case invalidContext
        case notInteractive
        case appCancel
        
        var localizedDescription: String {
            switch self {
            case .biometryNotAvailable:
                return "Biometric authentication is not available on this device"
            case .biometryNotEnrolled:
                return "No biometric data is enrolled"
            case .biometryLockout:
                return "Biometric authentication is locked due to too many failed attempts"
            case .userCancel:
                return "User canceled the authentication"
            case .userFallback:
                return "User chose to use fallback authentication"
            case .systemCancel:
                return "System canceled the authentication"
            case .passcodeNotSet:
                return "Device passcode is not set"
            case .authenticationFailed:
                return "Authentication failed"
            case .invalidContext:
                return "Invalid authentication context"
            case .notInteractive:
                return "Authentication requires user interaction"
            case .appCancel:
                return "App canceled the authentication"
            }
        }
    }
    
    var biometricType: BiometricType {
        let _ = context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: nil)
        
        switch context.biometryType {
        case .none:
            return .none
        case .touchID:
            return .touchID
        case .faceID:
            return .faceID
        @unknown default:
            return .none
        }
    }
    
    func canUseBiometrics() -> Bool {
        var error: NSError?
        return context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error)
    }
    
    func authenticateUser(reason: String, fallbackTitle: String? = "Enter Passcode") async throws {
        context.localizedReason = reason
        context.localizedFallbackTitle = fallbackTitle
        context.localizedCancelTitle = "Cancel"
        
        if #available(iOS 10.0, *) {
            context.touchIDAuthenticationAllowableReuseDuration = 10
        }
        
        do {
            let success = try await context.evaluatePolicy(
                .deviceOwnerAuthenticationWithBiometrics,
                localizedReason: reason
            )
            
            if !success {
                throw AuthenticationError.authenticationFailed
            }
        } catch let error as LAError {
            throw mapLAError(error)
        } catch {
            throw AuthenticationError.authenticationFailed
        }
    }
    
    func authenticateWithPasscode(reason: String) async throws {
        let newContext = LAContext()
        newContext.localizedReason = reason
        
        do {
            let success = try await newContext.evaluatePolicy(
                .deviceOwnerAuthentication,
                localizedReason: reason
            )
            
            if !success {
                throw AuthenticationError.authenticationFailed
            }
        } catch let error as LAError {
            throw mapLAError(error)
        } catch {
            throw AuthenticationError.authenticationFailed
        }
    }
    
    func evaluateDeviceOwnerAuthentication() async throws {
        let policy = LAPolicy.deviceOwnerAuthentication
        var error: NSError?
        
        guard context.canEvaluatePolicy(policy, error: &error) else {
            if let error = error as? LAError {
                throw mapLAError(error)
            }
            throw AuthenticationError.biometryNotAvailable
        }
        
        do {
            let success = try await context.evaluatePolicy(
                policy,
                localizedReason: "Authenticate to access secure features"
            )
            
            if !success {
                throw AuthenticationError.authenticationFailed
            }
        } catch let error as LAError {
            throw mapLAError(error)
        }
    }
    
    private func mapLAError(_ error: LAError) -> AuthenticationError {
        switch error.code {
        case .biometryNotAvailable:
            return .biometryNotAvailable
        case .biometryNotEnrolled:
            return .biometryNotEnrolled
        case .biometryLockout:
            return .biometryLockout
        case .userCancel:
            return .userCancel
        case .userFallback:
            return .userFallback
        case .systemCancel:
            return .systemCancel
        case .passcodeNotSet:
            return .passcodeNotSet
        case .authenticationFailed:
            return .authenticationFailed
        case .invalidContext:
            return .invalidContext
        case .notInteractive:
            return .notInteractive
        case .appCancel:
            return .appCancel
        default:
            return .authenticationFailed
        }
    }
    
    func invalidateContext() {
        context.invalidate()
    }
}
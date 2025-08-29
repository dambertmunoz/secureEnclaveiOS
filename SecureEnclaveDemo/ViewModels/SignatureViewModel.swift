import SwiftUI

@MainActor
class SignatureViewModel: ObservableObject {
    @Published var signature = Data()
    @Published var signatureHex = ""
    @Published var hasSignature = false
    @Published var signatureValid = false
    @Published var verificationPerformed = false
    @Published var hasSecureEnclaveKey = false
    @Published var showAlert = false
    @Published var alertMessage = ""
    
    private var originalDocument = ""
    private var currentDocument = ""
    
    private let secureEnclaveManager = SecureEnclaveManager()
    private let cryptoExamples = CryptographyExamples()
    
    func checkSecureEnclaveKey() {
        do {
            _ = try secureEnclaveManager.getPrivateKey()
            hasSecureEnclaveKey = true
        } catch {
            hasSecureEnclaveKey = false
        }
    }
    
    func signDocument(_ document: String) async {
        originalDocument = document
        currentDocument = document
        verificationPerformed = false
        
        do {
            let result = try await cryptoExamples.demonstrateDigitalSignature()
            signature = result.signature
            signatureHex = result.signature.map { String(format: "%02x", $0) }.joined()
            hasSignature = true
            
            alertMessage = "Document signed successfully"
            showAlert = true
        } catch {
            alertMessage = "Signing failed: \(error.localizedDescription)"
            showAlert = true
        }
    }
    
    func verifySignature() async {
        guard hasSignature else { return }
        
        do {
            signatureValid = try cryptoExamples.verifyDigitalSignature(
                signature: signature,
                message: currentDocument
            )
            verificationPerformed = true
            
            if signatureValid {
                alertMessage = "Signature is valid"
            } else {
                alertMessage = "Signature is invalid - document may have been tampered"
            }
            showAlert = true
        } catch {
            alertMessage = "Verification failed: \(error.localizedDescription)"
            showAlert = true
        }
    }
    
    func tamperDocument() {
        currentDocument = originalDocument + "\n\n[TAMPERED]"
        verificationPerformed = false
        alertMessage = "Document has been tampered with"
        showAlert = true
    }
}
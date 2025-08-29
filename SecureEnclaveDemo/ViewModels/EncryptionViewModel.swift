import SwiftUI
import CryptoKit

@MainActor
class EncryptionViewModel: ObservableObject {
    @Published var encryptedData = Data()
    @Published var encryptedDataHex = ""
    @Published var decryptedMessage = ""
    @Published var hasSecureEnclaveKey = false
    @Published var showAlert = false
    @Published var alertMessage = ""
    
    @Published var aesEncryptedData = Data()
    @Published var aesEncryptedBase64 = ""
    @Published var aesDecryptedMessage = ""
    private var aesKey: SymmetricKey?
    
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
    
    func encryptWithSecureEnclave(_ message: String) async {
        decryptedMessage = ""
        
        do {
            let result = try await cryptoExamples.demonstrateSecureEnclaveEncryption()
            encryptedData = result.encrypted
            encryptedDataHex = result.encrypted.map { String(format: "%02x", $0) }.joined()
            
            alertMessage = "Message encrypted successfully"
            showAlert = true
        } catch {
            alertMessage = "Encryption failed: \(error.localizedDescription)"
            showAlert = true
        }
    }
    
    func decryptWithSecureEnclave() async {
        guard !encryptedData.isEmpty else { return }
        
        do {
            decryptedMessage = try await cryptoExamples.demonstrateSecureEnclaveDecryption(encrypted: encryptedData)
            alertMessage = "Message decrypted successfully"
            showAlert = true
        } catch {
            alertMessage = "Decryption failed: \(error.localizedDescription)"
            showAlert = true
        }
    }
    
    func encryptWithAES(_ message: String) async {
        aesDecryptedMessage = ""
        
        do {
            let result = try cryptoExamples.demonstrateSymmetricEncryption()
            aesEncryptedData = result.encrypted
            aesEncryptedBase64 = result.encrypted.base64EncodedString()
            aesKey = result.key
            
            alertMessage = "AES encryption successful"
            showAlert = true
        } catch {
            alertMessage = "AES encryption failed: \(error.localizedDescription)"
            showAlert = true
        }
    }
    
    func decryptWithAES() async {
        guard !aesEncryptedData.isEmpty, let key = aesKey else { return }
        
        do {
            aesDecryptedMessage = try cryptoExamples.decryptSymmetric(encrypted: aesEncryptedData, key: key)
            alertMessage = "AES decryption successful"
            showAlert = true
        } catch {
            alertMessage = "AES decryption failed: \(error.localizedDescription)"
            showAlert = true
        }
    }
}
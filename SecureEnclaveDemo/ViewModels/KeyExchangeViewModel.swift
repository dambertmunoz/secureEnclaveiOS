import SwiftUI
import CryptoKit

@MainActor
class KeyExchangeViewModel: ObservableObject {
    @Published var exchangePerformed = false
    @Published var alicePublicKey = ""
    @Published var bobPublicKey = ""
    @Published var aliceSharedSecret = ""
    @Published var bobSharedSecret = ""
    @Published var secretsMatch = false
    @Published var showAlert = false
    @Published var alertMessage = ""
    
    func performKeyExchange() async {
        let alicePrivateKey = P256.KeyAgreement.PrivateKey()
        let alicePublic = alicePrivateKey.publicKey
        
        let bobPrivateKey = P256.KeyAgreement.PrivateKey()
        let bobPublic = bobPrivateKey.publicKey
        
        do {
            let aliceShared = try alicePrivateKey.sharedSecretFromKeyAgreement(with: bobPublic)
            let bobShared = try bobPrivateKey.sharedSecretFromKeyAgreement(with: alicePublic)
            
            let salt = "SecureEnclave Demo".data(using: .utf8)!
            
            let aliceSymmetricKey = aliceShared.hkdfDerivedSymmetricKey(
                using: SHA256.self,
                salt: salt,
                sharedInfo: Data(),
                outputByteCount: 32
            )
            
            let bobSymmetricKey = bobShared.hkdfDerivedSymmetricKey(
                using: SHA256.self,
                salt: salt,
                sharedInfo: Data(),
                outputByteCount: 32
            )
            
            alicePublicKey = alicePublic.rawRepresentation.map { String(format: "%02x", $0) }.joined()
            bobPublicKey = bobPublic.rawRepresentation.map { String(format: "%02x", $0) }.joined()
            
            aliceSharedSecret = aliceSymmetricKey.withUnsafeBytes { bytes in
                Data(bytes).map { String(format: "%02x", $0) }.joined()
            }
            
            bobSharedSecret = bobSymmetricKey.withUnsafeBytes { bytes in
                Data(bytes).map { String(format: "%02x", $0) }.joined()
            }
            
            secretsMatch = aliceSymmetricKey == bobSymmetricKey
            exchangePerformed = true
            
            alertMessage = "Key exchange completed successfully"
            showAlert = true
        } catch {
            alertMessage = "Key exchange failed: \(error.localizedDescription)"
            showAlert = true
        }
    }
}
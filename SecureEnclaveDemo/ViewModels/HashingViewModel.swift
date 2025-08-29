import SwiftUI
import CryptoKit

@MainActor
class HashingViewModel: ObservableObject {
    @Published var hashes: [String: String] = [:]
    @Published var hmacResult = ""
    @Published var hmacVerified: Bool?
    @Published var randomData: [String: String] = [:]
    @Published var showAlert = false
    @Published var alertMessage = ""
    
    private let cryptoExamples = CryptographyExamples()
    private var hmacKey: SymmetricKey?
    private var hmacData: Data?
    
    func generateHashes(for input: String) async {
        do {
            hashes = try cryptoExamples.demonstrateHashing()
            alertMessage = "Hashes generated successfully"
            showAlert = true
        } catch {
            alertMessage = "Hashing failed: \(error.localizedDescription)"
            showAlert = true
        }
    }
    
    func generateHMAC(for input: String) async {
        do {
            hmacData = try cryptoExamples.demonstrateHMAC()
            hmacResult = hmacData!.map { String(format: "%02x", $0) }.joined()
            
            hmacKey = SymmetricKey(size: .bits256)
            hmacVerified = nil
            
            alertMessage = "HMAC generated successfully"
            showAlert = true
        } catch {
            alertMessage = "HMAC generation failed: \(error.localizedDescription)"
            showAlert = true
        }
    }
    
    func verifyHMAC(for input: String) async {
        guard let key = hmacKey, let data = hmacData else {
            alertMessage = "No HMAC to verify"
            showAlert = true
            return
        }
        
        do {
            hmacVerified = try cryptoExamples.verifyHMAC(message: input, hmac: data, key: key)
            alertMessage = hmacVerified! ? "HMAC verified successfully" : "HMAC verification failed"
            showAlert = true
        } catch {
            alertMessage = "HMAC verification error: \(error.localizedDescription)"
            showAlert = true
        }
    }
    
    func generateRandomData() async {
        let random = cryptoExamples.demonstrateSecureRandomGeneration()
        
        if let error = random["error"] as? String {
            alertMessage = error
            showAlert = true
            return
        }
        
        randomData = [:]
        
        if let hex = random["randomHex"] as? String {
            randomData["Hex (32 bytes)"] = String(hex.prefix(32)) + "..."
        }
        
        if let int = random["randomInt"] as? UInt32 {
            randomData["Random UInt32"] = String(int)
        }
        
        if let double = random["randomDouble"] as? Double {
            randomData["Random Double"] = String(format: "%.6f", double)
        }
        
        alertMessage = "Random data generated"
        showAlert = true
    }
}
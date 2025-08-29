import SwiftUI

struct PasswordItem: Hashable {
    let service: String
    let account: String
}

@MainActor
class PasswordManagerViewModel: ObservableObject {
    @Published var retrievedPassword = ""
    @Published var showPassword = false
    @Published var savedPasswords: [PasswordItem] = []
    @Published var showAlert = false
    @Published var alertMessage = ""
    
    private let storageManager = SecureStorageManager()
    
    func savePassword(password: String, account: String, service: String, requiresBiometry: Bool) async {
        do {
            try storageManager.savePassword(
                password,
                for: account,
                service: service,
                requiresBiometry: requiresBiometry
            )
            
            alertMessage = "Password saved successfully"
            showAlert = true
            await loadSavedPasswords()
        } catch {
            alertMessage = "Save failed: \(error.localizedDescription)"
            showAlert = true
        }
    }
    
    func getPassword(account: String, service: String) async {
        showPassword = false
        
        do {
            retrievedPassword = try storageManager.getPassword(
                for: account,
                service: service,
                authenticationPrompt: "Authenticate to access password"
            )
            
            alertMessage = "Password retrieved successfully"
            showAlert = true
        } catch {
            retrievedPassword = ""
            alertMessage = "Retrieval failed: \(error.localizedDescription)"
            showAlert = true
        }
    }
    
    func deletePassword(account: String, service: String) async {
        do {
            try storageManager.deletePassword(for: account, service: service)
            retrievedPassword = ""
            showPassword = false
            
            alertMessage = "Password deleted successfully"
            showAlert = true
            await loadSavedPasswords()
        } catch {
            alertMessage = "Deletion failed: \(error.localizedDescription)"
            showAlert = true
        }
    }
    
    func loadSavedPasswords() async {
        do {
            let items = try storageManager.getAllItems(of: .genericPassword)
            
            savedPasswords = items.compactMap { item in
                guard let account = item[kSecAttrAccount as String] as? String,
                      let service = item[kSecAttrService as String] as? String else {
                    return nil
                }
                return PasswordItem(service: service, account: account)
            }.sorted { $0.service < $1.service }
        } catch {
            savedPasswords = []
        }
    }
}
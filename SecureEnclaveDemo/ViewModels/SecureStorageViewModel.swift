import SwiftUI

@MainActor
class SecureStorageViewModel: ObservableObject {
    @Published var retrievedData = ""
    @Published var storedItems: [String] = []
    @Published var showAlert = false
    @Published var alertMessage = ""
    
    private let storageManager = SecureStorageManager()
    
    func saveData(key: String, data: String, requireBiometry: Bool) async {
        guard let dataToSave = data.data(using: .utf8) else {
            alertMessage = "Invalid data format"
            showAlert = true
            return
        }
        
        do {
            try storageManager.saveData(dataToSave, for: key, requiresBiometry: requireBiometry)
            alertMessage = "Data saved successfully"
            showAlert = true
            await loadStoredItems()
        } catch {
            alertMessage = "Save failed: \(error.localizedDescription)"
            showAlert = true
        }
    }
    
    func getData(key: String) async {
        do {
            let data = try storageManager.getData(
                for: key,
                authenticationPrompt: "Authenticate to access secure data"
            )
            
            if let string = String(data: data, encoding: .utf8) {
                retrievedData = string
                alertMessage = "Data retrieved successfully"
            } else {
                alertMessage = "Could not decode data"
            }
            showAlert = true
        } catch {
            alertMessage = "Retrieval failed: \(error.localizedDescription)"
            showAlert = true
            retrievedData = ""
        }
    }
    
    func deleteData(key: String) async {
        do {
            try storageManager.deleteData(for: key)
            retrievedData = ""
            alertMessage = "Data deleted successfully"
            showAlert = true
            await loadStoredItems()
        } catch {
            alertMessage = "Deletion failed: \(error.localizedDescription)"
            showAlert = true
        }
    }
    
    func loadStoredItems() async {
        do {
            let items = try storageManager.getAllItems(of: .genericPassword)
            storedItems = items.compactMap { item in
                item[kSecAttrAccount as String] as? String
            }.sorted()
        } catch {
            storedItems = []
        }
    }
}
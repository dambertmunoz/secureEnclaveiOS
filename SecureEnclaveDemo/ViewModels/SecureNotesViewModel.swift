import SwiftUI

struct SecureNote: Identifiable {
    let id: String
    let title: String
    let date: Date
}

@MainActor
class SecureNotesViewModel: ObservableObject {
    @Published var notes: [SecureNote] = []
    @Published var decryptedNotes: [String: String] = [:]
    @Published var showAlert = false
    @Published var alertMessage = ""
    
    private let storageManager = SecureStorageManager()
    private let secureEnclaveManager = SecureEnclaveManager()
    
    func saveNote(title: String, content: String) async {
        let noteId = UUID().uuidString
        let metadata = [
            "title": title,
            "date": Date().timeIntervalSince1970.description
        ]
        
        do {
            try secureEnclaveManager.generateKey(requiresBiometry: true)
            
            guard let contentData = content.data(using: .utf8) else {
                throw SecureEnclaveManager.SecureEnclaveError.encryptionFailed
            }
            
            let encryptedData = try secureEnclaveManager.encryptData(contentData)
            
            try storageManager.saveData(encryptedData, for: "note_\(noteId)", requiresBiometry: true)
            
            if let metadataData = try? JSONSerialization.data(withJSONObject: metadata) {
                try storageManager.saveData(metadataData, for: "meta_\(noteId)", requiresBiometry: false)
            }
            
            alertMessage = "Note saved successfully"
            showAlert = true
            await loadNotes()
        } catch {
            alertMessage = "Save failed: \(error.localizedDescription)"
            showAlert = true
        }
    }
    
    func loadNotes() async {
        do {
            let items = try storageManager.getAllItems(of: .genericPassword)
            
            notes = items.compactMap { item in
                guard let key = item[kSecAttrAccount as String] as? String,
                      key.hasPrefix("meta_") else { return nil }
                
                let noteId = String(key.dropFirst(5))
                
                do {
                    let metaData = try storageManager.getData(for: key)
                    guard let metadata = try? JSONSerialization.jsonObject(with: metaData) as? [String: String],
                          let title = metadata["title"],
                          let dateString = metadata["date"],
                          let dateInterval = Double(dateString) else { return nil }
                    
                    return SecureNote(
                        id: noteId,
                        title: title,
                        date: Date(timeIntervalSince1970: dateInterval)
                    )
                } catch {
                    return nil
                }
            }.sorted { $0.date > $1.date }
        } catch {
            notes = []
        }
    }
    
    func decryptNote(id: String) async -> Bool {
        do {
            let encryptedData = try storageManager.getData(
                for: "note_\(id)",
                authenticationPrompt: "Authenticate to access secure note"
            )
            
            let decryptedData = try secureEnclaveManager.decryptData(
                encryptedData,
                authenticationReason: "Decrypt secure note"
            )
            
            guard let content = String(data: decryptedData, encoding: .utf8) else {
                throw SecureEnclaveManager.SecureEnclaveError.decryptionFailed
            }
            
            decryptedNotes[id] = content
            return true
        } catch {
            alertMessage = "Decryption failed: \(error.localizedDescription)"
            showAlert = true
            return false
        }
    }
    
    func updateNote(id: String, title: String, content: String) async {
        await deleteNote(id: id)
        await saveNote(title: title, content: content)
    }
    
    func deleteNote(id: String) async {
        do {
            try storageManager.deleteData(for: "note_\(id)")
            try storageManager.deleteData(for: "meta_\(id)")
            
            decryptedNotes.removeValue(forKey: id)
            
            alertMessage = "Note deleted successfully"
            showAlert = true
            await loadNotes()
        } catch {
            alertMessage = "Deletion failed: \(error.localizedDescription)"
            showAlert = true
        }
    }
}
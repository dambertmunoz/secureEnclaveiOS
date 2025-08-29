import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = SecureEnclaveViewModel()
    
    var body: some View {
        NavigationView {
            List {
                Section("Device Information") {
                    HStack {
                        Text("Secure Enclave Available")
                        Spacer()
                        Text(viewModel.isSecureEnclaveAvailable ? "Yes" : "No")
                            .foregroundColor(viewModel.isSecureEnclaveAvailable ? .green : .red)
                    }
                    
                    HStack {
                        Text("Biometric Type")
                        Spacer()
                        Text(viewModel.biometricType)
                    }
                }
                
                Section("Key Management") {
                    Button("Generate Key (No Biometry)") {
                        Task {
                            await viewModel.generateKey(requiresBiometry: false)
                        }
                    }
                    
                    Button("Generate Key (With Biometry)") {
                        Task {
                            await viewModel.generateKey(requiresBiometry: true)
                        }
                    }
                    
                    Button("Delete Key") {
                        viewModel.deleteKey()
                    }
                    
                    if viewModel.hasKey {
                        Text("Key Status: Present")
                            .foregroundColor(.green)
                    } else {
                        Text("Key Status: Not Present")
                            .foregroundColor(.gray)
                    }
                }
                
                Section("Authentication Examples") {
                    NavigationLink(destination: BiometricAuthView()) {
                        Label("Biometric Authentication", systemImage: "faceid")
                    }
                    
                    NavigationLink(destination: PasscodeAuthView()) {
                        Label("Passcode Authentication", systemImage: "lock.shield")
                    }
                }
                
                Section("Cryptography Examples") {
                    NavigationLink(destination: EncryptionView()) {
                        Label("Encryption/Decryption", systemImage: "lock.doc")
                    }
                    
                    NavigationLink(destination: SignatureView()) {
                        Label("Digital Signatures", systemImage: "signature")
                    }
                    
                    NavigationLink(destination: HashingView()) {
                        Label("Hashing Examples", systemImage: "number")
                    }
                }
                
                Section("Secure Storage") {
                    NavigationLink(destination: SecureStorageView()) {
                        Label("Keychain Storage", systemImage: "key.icloud")
                    }
                    
                    NavigationLink(destination: PasswordManagerView()) {
                        Label("Password Manager", systemImage: "person.badge.key")
                    }
                }
                
                Section("Advanced Examples") {
                    NavigationLink(destination: KeyExchangeView()) {
                        Label("Key Exchange", systemImage: "arrow.triangle.2.circlepath")
                    }
                    
                    NavigationLink(destination: SecureNotesView()) {
                        Label("Secure Notes", systemImage: "note.text")
                    }
                }
            }
            .navigationTitle("Secure Enclave Demo")
            .alert("Status", isPresented: $viewModel.showAlert) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(viewModel.alertMessage)
            }
        }
    }
}
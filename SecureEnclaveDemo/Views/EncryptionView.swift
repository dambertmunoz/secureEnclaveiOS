import SwiftUI

struct EncryptionView: View {
    @StateObject private var viewModel = EncryptionViewModel()
    @State private var messageToEncrypt = "Hello, Secure Enclave! This is a test message."
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                GroupBox("Secure Enclave Encryption") {
                    VStack(alignment: .leading, spacing: 15) {
                        Text("Enter message to encrypt:")
                        TextField("Message", text: $messageToEncrypt, axis: .vertical)
                            .textFieldStyle(.roundedBorder)
                            .lineLimit(3...6)
                        
                        Button("Encrypt with Secure Enclave") {
                            Task { await viewModel.encryptWithSecureEnclave(messageToEncrypt) }
                        }
                        .buttonStyle(.borderedProminent)
                        .disabled(!viewModel.hasSecureEnclaveKey)
                        
                        if !viewModel.hasSecureEnclaveKey {
                            Text("Generate a key first from the main screen")
                                .font(.caption)
                                .foregroundColor(.red)
                        }
                        
                        if !viewModel.encryptedData.isEmpty {
                            VStack(alignment: .leading) {
                                Text("Encrypted (hex):")
                                    .font(.caption)
                                Text(viewModel.encryptedDataHex)
                                    .font(.system(.caption, design: .monospaced))
                                    .textSelection(.enabled)
                                    .lineLimit(3)
                                    .truncationMode(.middle)
                            }
                            
                            Button("Decrypt with Secure Enclave") {
                                Task { await viewModel.decryptWithSecureEnclave() }
                            }
                            .buttonStyle(.bordered)
                        }
                        
                        if !viewModel.decryptedMessage.isEmpty {
                            VStack(alignment: .leading) {
                                Text("Decrypted:")
                                    .font(.caption)
                                Text(viewModel.decryptedMessage)
                                    .textSelection(.enabled)
                            }
                        }
                    }
                }
                
                GroupBox("Symmetric Encryption (AES-GCM)") {
                    VStack(alignment: .leading, spacing: 15) {
                        Button("Encrypt with AES") {
                            Task { await viewModel.encryptWithAES(messageToEncrypt) }
                        }
                        .buttonStyle(.borderedProminent)
                        
                        if !viewModel.aesEncryptedData.isEmpty {
                            VStack(alignment: .leading) {
                                Text("Encrypted (base64):")
                                    .font(.caption)
                                Text(viewModel.aesEncryptedBase64)
                                    .font(.system(.caption, design: .monospaced))
                                    .textSelection(.enabled)
                                    .lineLimit(3)
                                    .truncationMode(.middle)
                            }
                            
                            Button("Decrypt AES") {
                                Task { await viewModel.decryptWithAES() }
                            }
                            .buttonStyle(.bordered)
                        }
                        
                        if !viewModel.aesDecryptedMessage.isEmpty {
                            VStack(alignment: .leading) {
                                Text("Decrypted:")
                                    .font(.caption)
                                Text(viewModel.aesDecryptedMessage)
                                    .textSelection(.enabled)
                            }
                        }
                    }
                }
                
                GroupBox("Security Notes") {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Secure Enclave:")
                            .font(.headline)
                        Text("• Hardware-based key storage")
                        Text("• Keys never leave the secure processor")
                        Text("• Requires user authentication for decryption")
                        Text("• Maximum security for sensitive data")
                        
                        Text("\nAES-GCM:")
                            .font(.headline)
                        Text("• Fast symmetric encryption")
                        Text("• Good for large data")
                        Text("• Key must be stored securely")
                        Text("• Includes authentication tag")
                    }
                    .font(.caption)
                }
            }
            .padding()
        }
        .navigationTitle("Encryption/Decryption")
        .navigationBarTitleDisplayMode(.inline)
        .alert("Status", isPresented: $viewModel.showAlert) {
            Button("OK") { }
        } message: {
            Text(viewModel.alertMessage)
        }
        .onAppear {
            viewModel.checkSecureEnclaveKey()
        }
    }
}
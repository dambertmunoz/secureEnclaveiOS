import SwiftUI

struct SignatureView: View {
    @StateObject private var viewModel = SignatureViewModel()
    @State private var documentText = """
    AGREEMENT DOCUMENT
    
    This is a sample document that requires digital signature.
    Date: \(Date().formatted())
    
    By signing this document, you acknowledge that you have read and understood the terms.
    """
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                GroupBox("Document to Sign") {
                    VStack(alignment: .leading, spacing: 10) {
                        TextEditor(text: $documentText)
                            .frame(minHeight: 150)
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                            )
                        
                        Button("Sign Document") {
                            Task { await viewModel.signDocument(documentText) }
                        }
                        .buttonStyle(.borderedProminent)
                        .disabled(!viewModel.hasSecureEnclaveKey)
                        
                        if !viewModel.hasSecureEnclaveKey {
                            Text("Generate a key first from the main screen")
                                .font(.caption)
                                .foregroundColor(.red)
                        }
                    }
                }
                
                if viewModel.hasSignature {
                    GroupBox("Digital Signature") {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Signature (hex):")
                                .font(.caption)
                            Text(viewModel.signatureHex)
                                .font(.system(.caption, design: .monospaced))
                                .textSelection(.enabled)
                                .lineLimit(3)
                                .truncationMode(.middle)
                            
                            HStack {
                                Button("Verify Signature") {
                                    Task { await viewModel.verifySignature() }
                                }
                                .buttonStyle(.bordered)
                                
                                Button("Tamper Document") {
                                    viewModel.tamperDocument()
                                }
                                .buttonStyle(.bordered)
                                .tint(.orange)
                            }
                            
                            if viewModel.verificationPerformed {
                                HStack {
                                    Image(systemName: viewModel.signatureValid ? "checkmark.seal.fill" : "xmark.seal.fill")
                                        .foregroundColor(viewModel.signatureValid ? .green : .red)
                                    Text(viewModel.signatureValid ? "Signature Valid" : "Signature Invalid")
                                        .foregroundColor(viewModel.signatureValid ? .green : .red)
                                }
                            }
                        }
                    }
                }
                
                GroupBox("Signature Properties") {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("• Non-repudiation: Signer cannot deny signing")
                        Text("• Integrity: Detects any document changes")
                        Text("• Authentication: Proves signer's identity")
                        Text("• Hardware-backed: Private key in Secure Enclave")
                    }
                    .font(.caption)
                }
                
                GroupBox("Use Cases") {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("• Legal documents")
                        Text("• Financial transactions")
                        Text("• Code signing")
                        Text("• Email authentication")
                        Text("• API request signing")
                    }
                    .font(.caption)
                }
            }
            .padding()
        }
        .navigationTitle("Digital Signatures")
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
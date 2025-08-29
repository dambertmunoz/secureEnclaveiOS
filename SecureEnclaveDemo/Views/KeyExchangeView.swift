import SwiftUI

struct KeyExchangeView: View {
    @StateObject private var viewModel = KeyExchangeViewModel()
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                GroupBox("Elliptic Curve Diffie-Hellman") {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("ECDH allows two parties to establish a shared secret over an insecure channel")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        Button("Demonstrate Key Exchange") {
                            Task {
                                await viewModel.performKeyExchange()
                            }
                        }
                        .buttonStyle(.borderedProminent)
                    }
                }
                
                if viewModel.exchangePerformed {
                    GroupBox("Alice's Keys") {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Public Key:")
                                .font(.caption)
                            Text(viewModel.alicePublicKey)
                                .font(.system(.caption, design: .monospaced))
                                .lineLimit(2)
                                .truncationMode(.middle)
                            
                            Text("Shared Secret:")
                                .font(.caption)
                                .padding(.top, 5)
                            Text(viewModel.aliceSharedSecret)
                                .font(.system(.caption, design: .monospaced))
                                .lineLimit(2)
                                .truncationMode(.middle)
                        }
                    }
                    
                    GroupBox("Bob's Keys") {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Public Key:")
                                .font(.caption)
                            Text(viewModel.bobPublicKey)
                                .font(.system(.caption, design: .monospaced))
                                .lineLimit(2)
                                .truncationMode(.middle)
                            
                            Text("Shared Secret:")
                                .font(.caption)
                                .padding(.top, 5)
                            Text(viewModel.bobSharedSecret)
                                .font(.system(.caption, design: .monospaced))
                                .lineLimit(2)
                                .truncationMode(.middle)
                        }
                    }
                    
                    GroupBox("Result") {
                        HStack {
                            Image(systemName: viewModel.secretsMatch ? "checkmark.circle.fill" : "xmark.circle.fill")
                                .foregroundColor(viewModel.secretsMatch ? .green : .red)
                            Text(viewModel.secretsMatch ? "Shared secrets match!" : "Shared secrets don't match")
                        }
                    }
                }
                
                GroupBox("How It Works") {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("1. Alice generates a key pair (private + public)")
                        Text("2. Bob generates a key pair (private + public)")
                        Text("3. They exchange public keys")
                        Text("4. Alice combines her private key with Bob's public key")
                        Text("5. Bob combines his private key with Alice's public key")
                        Text("6. Both arrive at the same shared secret")
                    }
                    .font(.caption)
                }
                
                GroupBox("Use Cases") {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("• Secure messaging (Signal, WhatsApp)")
                        Text("• TLS/SSL connections")
                        Text("• VPN tunnels")
                        Text("• Cryptocurrency wallets")
                        Text("• IoT device pairing")
                    }
                    .font(.caption)
                }
            }
            .padding()
        }
        .navigationTitle("Key Exchange")
        .navigationBarTitleDisplayMode(.inline)
        .alert("Status", isPresented: $viewModel.showAlert) {
            Button("OK") { }
        } message: {
            Text(viewModel.alertMessage)
        }
    }
}
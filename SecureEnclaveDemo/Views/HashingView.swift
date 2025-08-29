import SwiftUI

struct HashingView: View {
    @StateObject private var viewModel = HashingViewModel()
    @State private var inputText = "Enter text to hash"
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                GroupBox("Input") {
                    VStack(alignment: .leading, spacing: 10) {
                        TextField("Text to hash", text: $inputText, axis: .vertical)
                            .textFieldStyle(.roundedBorder)
                            .lineLimit(1...5)
                        
                        Button("Generate Hashes") {
                            Task {
                                await viewModel.generateHashes(for: inputText)
                            }
                        }
                        .buttonStyle(.borderedProminent)
                    }
                }
                
                if !viewModel.hashes.isEmpty {
                    GroupBox("Hash Results") {
                        VStack(alignment: .leading, spacing: 15) {
                            ForEach(viewModel.hashes.sorted(by: { $0.key < $1.key }), id: \.key) { hash in
                                VStack(alignment: .leading, spacing: 5) {
                                    Text(hash.key)
                                        .font(.headline)
                                    Text(hash.value)
                                        .font(.system(.caption, design: .monospaced))
                                        .textSelection(.enabled)
                                        .lineLimit(2)
                                        .truncationMode(.middle)
                                }
                            }
                        }
                    }
                }
                
                GroupBox("HMAC Example") {
                    VStack(alignment: .leading, spacing: 10) {
                        Button("Generate HMAC") {
                            Task {
                                await viewModel.generateHMAC(for: inputText)
                            }
                        }
                        .buttonStyle(.bordered)
                        
                        if !viewModel.hmacResult.isEmpty {
                            Text("HMAC-SHA256:")
                                .font(.caption)
                            Text(viewModel.hmacResult)
                                .font(.system(.caption, design: .monospaced))
                                .textSelection(.enabled)
                                .lineLimit(2)
                                .truncationMode(.middle)
                            
                            Button("Verify HMAC") {
                                Task {
                                    await viewModel.verifyHMAC(for: inputText)
                                }
                            }
                            .buttonStyle(.bordered)
                            
                            if viewModel.hmacVerified != nil {
                                HStack {
                                    Image(systemName: viewModel.hmacVerified! ? "checkmark.circle.fill" : "xmark.circle.fill")
                                        .foregroundColor(viewModel.hmacVerified! ? .green : .red)
                                    Text(viewModel.hmacVerified! ? "HMAC Valid" : "HMAC Invalid")
                                }
                            }
                        }
                    }
                }
                
                GroupBox("Secure Random") {
                    VStack(alignment: .leading, spacing: 10) {
                        Button("Generate Random Data") {
                            Task {
                                await viewModel.generateRandomData()
                            }
                        }
                        .buttonStyle(.bordered)
                        
                        if !viewModel.randomData.isEmpty {
                            ForEach(viewModel.randomData.sorted(by: { $0.key < $1.key }), id: \.key) { item in
                                HStack {
                                    Text("\(item.key):")
                                    Spacer()
                                    Text("\(item.value)")
                                        .textSelection(.enabled)
                                }
                                .font(.caption)
                            }
                        }
                    }
                }
                
                GroupBox("Hash Properties") {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("• One-way: Cannot reverse hash to original")
                        Text("• Deterministic: Same input = same hash")
                        Text("• Avalanche effect: Small change = big difference")
                        Text("• Fixed size output regardless of input")
                        Text("• Collision resistant: Hard to find duplicates")
                    }
                    .font(.caption)
                }
            }
            .padding()
        }
        .navigationTitle("Hashing & Random")
        .navigationBarTitleDisplayMode(.inline)
        .alert("Status", isPresented: $viewModel.showAlert) {
            Button("OK") { }
        } message: {
            Text(viewModel.alertMessage)
        }
    }
}
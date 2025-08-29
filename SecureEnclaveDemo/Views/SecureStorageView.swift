import SwiftUI

struct SecureStorageView: View {
    @StateObject private var viewModel = SecureStorageViewModel()
    @State private var keyToSave = ""
    @State private var dataToSave = ""
    @State private var requireBiometry = false
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                GroupBox("Save Data to Keychain") {
                    VStack(alignment: .leading, spacing: 10) {
                        TextField("Key", text: $keyToSave)
                            .textFieldStyle(.roundedBorder)
                        
                        TextField("Data to store", text: $dataToSave)
                            .textFieldStyle(.roundedBorder)
                        
                        Toggle("Require biometric authentication", isOn: $requireBiometry)
                        
                        Button("Save to Keychain") {
                            Task {
                                await viewModel.saveData(key: keyToSave, data: dataToSave, requireBiometry: requireBiometry)
                            }
                        }
                        .buttonStyle(.borderedProminent)
                        .disabled(keyToSave.isEmpty || dataToSave.isEmpty)
                    }
                }
                
                GroupBox("Retrieve Data") {
                    VStack(alignment: .leading, spacing: 10) {
                        if !viewModel.retrievedData.isEmpty {
                            Text("Retrieved: \(viewModel.retrievedData)")
                                .padding()
                                .background(Color.gray.opacity(0.1))
                                .cornerRadius(8)
                        }
                        
                        Button("Get Data") {
                            Task {
                                await viewModel.getData(key: keyToSave)
                            }
                        }
                        .buttonStyle(.bordered)
                        .disabled(keyToSave.isEmpty)
                        
                        Button("Delete Data") {
                            Task {
                                await viewModel.deleteData(key: keyToSave)
                            }
                        }
                        .buttonStyle(.bordered)
                        .tint(.red)
                        .disabled(keyToSave.isEmpty)
                    }
                }
                
                GroupBox("Stored Items") {
                    VStack(alignment: .leading, spacing: 10) {
                        if viewModel.storedItems.isEmpty {
                            Text("No items stored")
                                .foregroundColor(.secondary)
                        } else {
                            ForEach(viewModel.storedItems, id: \.self) { item in
                                HStack {
                                    Text(item)
                                    Spacer()
                                    Button("Load") {
                                        keyToSave = item
                                        Task {
                                            await viewModel.getData(key: item)
                                        }
                                    }
                                    .buttonStyle(.borderless)
                                }
                                .padding(.vertical, 2)
                            }
                        }
                        
                        Button("Refresh List") {
                            Task {
                                await viewModel.loadStoredItems()
                            }
                        }
                        .buttonStyle(.bordered)
                    }
                }
                
                GroupBox("Security Features") {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("• Hardware encryption")
                        Text("• Access control with biometrics")
                        Text("• Automatic lock on device lock")
                        Text("• Per-app sandboxing")
                        Text("• Secure data deletion")
                    }
                    .font(.caption)
                }
            }
            .padding()
        }
        .navigationTitle("Secure Storage")
        .navigationBarTitleDisplayMode(.inline)
        .alert("Status", isPresented: $viewModel.showAlert) {
            Button("OK") { }
        } message: {
            Text(viewModel.alertMessage)
        }
        .task {
            await viewModel.loadStoredItems()
        }
    }
}
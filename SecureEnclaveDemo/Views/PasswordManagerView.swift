import SwiftUI

struct PasswordManagerView: View {
    @StateObject private var viewModel = PasswordManagerViewModel()
    @State private var account = ""
    @State private var service = ""
    @State private var password = ""
    @State private var requireBiometry = false
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                GroupBox("Save Password") {
                    VStack(alignment: .leading, spacing: 10) {
                        TextField("Service (e.g., Gmail)", text: $service)
                            .textFieldStyle(.roundedBorder)
                        
                        TextField("Account (e.g., user@gmail.com)", text: $account)
                            .textFieldStyle(.roundedBorder)
                        
                        SecureField("Password", text: $password)
                            .textFieldStyle(.roundedBorder)
                        
                        Toggle("Require biometric authentication", isOn: $requireBiometry)
                        
                        Button("Save Password") {
                            Task {
                                await viewModel.savePassword(
                                    password: password,
                                    account: account,
                                    service: service,
                                    requiresBiometry: requireBiometry
                                )
                            }
                        }
                        .buttonStyle(.borderedProminent)
                        .disabled(account.isEmpty || service.isEmpty || password.isEmpty)
                    }
                }
                
                GroupBox("Retrieve Password") {
                    VStack(alignment: .leading, spacing: 10) {
                        if !viewModel.retrievedPassword.isEmpty {
                            HStack {
                                Text("Password:")
                                SecureField("", text: .constant(viewModel.retrievedPassword))
                                    .disabled(true)
                                Button(viewModel.showPassword ? "Hide" : "Show") {
                                    viewModel.showPassword.toggle()
                                }
                                .buttonStyle(.borderless)
                            }
                            
                            if viewModel.showPassword {
                                Text(viewModel.retrievedPassword)
                                    .font(.system(.body, design: .monospaced))
                                    .padding()
                                    .background(Color.gray.opacity(0.1))
                                    .cornerRadius(8)
                                    .textSelection(.enabled)
                            }
                        }
                        
                        HStack {
                            Button("Get Password") {
                                Task {
                                    await viewModel.getPassword(account: account, service: service)
                                }
                            }
                            .buttonStyle(.bordered)
                            .disabled(account.isEmpty || service.isEmpty)
                            
                            Button("Delete") {
                                Task {
                                    await viewModel.deletePassword(account: account, service: service)
                                }
                            }
                            .buttonStyle(.bordered)
                            .tint(.red)
                            .disabled(account.isEmpty || service.isEmpty)
                        }
                    }
                }
                
                GroupBox("Saved Passwords") {
                    VStack(alignment: .leading, spacing: 10) {
                        if viewModel.savedPasswords.isEmpty {
                            Text("No passwords saved")
                                .foregroundColor(.secondary)
                        } else {
                            ForEach(viewModel.savedPasswords, id: \.self) { item in
                                VStack(alignment: .leading, spacing: 5) {
                                    Text(item.service)
                                        .font(.headline)
                                    Text(item.account)
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                .padding(.vertical, 5)
                                .onTapGesture {
                                    service = item.service
                                    account = item.account
                                }
                            }
                        }
                    }
                }
                
                GroupBox("Security Best Practices") {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("• Use unique passwords for each service")
                        Text("• Enable biometric protection for sensitive accounts")
                        Text("• Regularly update passwords")
                        Text("• Never share your device passcode")
                        Text("• Passwords are encrypted in hardware")
                    }
                    .font(.caption)
                }
            }
            .padding()
        }
        .navigationTitle("Password Manager")
        .navigationBarTitleDisplayMode(.inline)
        .alert("Status", isPresented: $viewModel.showAlert) {
            Button("OK") { }
        } message: {
            Text(viewModel.alertMessage)
        }
        .task {
            await viewModel.loadSavedPasswords()
        }
    }
}
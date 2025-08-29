import SwiftUI

struct BiometricAuthView: View {
    @StateObject private var viewModel = BiometricAuthViewModel()
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                GroupBox("Biometric Information") {
                    VStack(alignment: .leading, spacing: 10) {
                        Label(viewModel.biometricType, systemImage: viewModel.biometricIcon)
                            .font(.headline)
                        
                        HStack {
                            Text("Available:")
                            Spacer()
                            Text(viewModel.isBiometricAvailable ? "Yes" : "No")
                                .foregroundColor(viewModel.isBiometricAvailable ? .green : .red)
                        }
                        
                        if !viewModel.isBiometricAvailable {
                            Text("Biometric authentication is not available. Please enroll biometric data in Settings.")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                }
                
                GroupBox("Authentication Tests") {
                    VStack(spacing: 15) {
                        Button(action: {
                            Task { await viewModel.authenticateWithBiometrics() }
                        }) {
                            Label("Test Biometric Authentication", systemImage: "faceid")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                        .disabled(!viewModel.isBiometricAvailable)
                        
                        Button(action: {
                            Task { await viewModel.authenticateWithPasscode() }
                        }) {
                            Label("Test Passcode Authentication", systemImage: "lock.shield")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.bordered)
                        
                        Button(action: {
                            Task { await viewModel.authenticateDeviceOwner() }
                        }) {
                            Label("Test Device Owner Auth", systemImage: "person.crop.circle.badge.checkmark")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.bordered)
                    }
                }
                
                GroupBox("Authentication Results") {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text("Last Result:")
                            Spacer()
                            Text(viewModel.lastAuthResult)
                                .foregroundColor(viewModel.authSuccess ? .green : .red)
                        }
                        
                        if !viewModel.authDetails.isEmpty {
                            Text("Details:")
                                .font(.headline)
                            Text(viewModel.authDetails)
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                
                GroupBox("Use Cases") {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("• App Login: Replace password with biometric")
                        Text("• Transaction Authorization: Confirm payments")
                        Text("• Access Control: Unlock sensitive features")
                        Text("• Document Signing: Authenticate before signing")
                    }
                    .font(.caption)
                }
            }
            .padding()
        }
        .navigationTitle("Biometric Authentication")
        .navigationBarTitleDisplayMode(.inline)
    }
}
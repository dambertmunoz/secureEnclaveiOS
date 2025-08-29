import SwiftUI

struct PasscodeAuthView: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                GroupBox("Passcode Authentication") {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Passcode authentication provides a fallback method when biometrics are unavailable or fail.")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        Text("Features:")
                            .font(.headline)
                        Text("• Works on all devices")
                        Text("• No enrollment required")
                        Text("• Integrates with device passcode")
                        Text("• Can be used as fallback for biometrics")
                    }
                }
                
                GroupBox("Implementation Example") {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Use LAContext with deviceOwnerAuthentication policy")
                            .font(.caption)
                        
                        Text("""
                        let context = LAContext()
                        try await context.evaluatePolicy(
                            .deviceOwnerAuthentication,
                            localizedReason: "Access secure data"
                        )
                        """)
                        .font(.system(.caption, design: .monospaced))
                        .padding()
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(8)
                    }
                }
            }
            .padding()
        }
        .navigationTitle("Passcode Auth")
        .navigationBarTitleDisplayMode(.inline)
    }
}
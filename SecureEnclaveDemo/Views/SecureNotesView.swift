import SwiftUI

struct SecureNotesView: View {
    @StateObject private var viewModel = SecureNotesViewModel()
    @State private var noteTitle = ""
    @State private var noteContent = ""
    @State private var selectedNoteId: String?
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                GroupBox("Create Secure Note") {
                    VStack(alignment: .leading, spacing: 10) {
                        TextField("Note Title", text: $noteTitle)
                            .textFieldStyle(.roundedBorder)
                        
                        TextEditor(text: $noteContent)
                            .frame(minHeight: 100)
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                            )
                        
                        HStack {
                            Button("Save Encrypted") {
                                Task {
                                    await viewModel.saveNote(title: noteTitle, content: noteContent)
                                    noteTitle = ""
                                    noteContent = ""
                                }
                            }
                            .buttonStyle(.borderedProminent)
                            .disabled(noteTitle.isEmpty || noteContent.isEmpty)
                            
                            if selectedNoteId != nil {
                                Button("Update") {
                                    Task {
                                        await viewModel.updateNote(
                                            id: selectedNoteId!,
                                            title: noteTitle,
                                            content: noteContent
                                        )
                                        selectedNoteId = nil
                                        noteTitle = ""
                                        noteContent = ""
                                    }
                                }
                                .buttonStyle(.bordered)
                                
                                Button("Cancel") {
                                    selectedNoteId = nil
                                    noteTitle = ""
                                    noteContent = ""
                                }
                                .buttonStyle(.bordered)
                                .tint(.orange)
                            }
                        }
                    }
                }
                
                GroupBox("Secure Notes") {
                    VStack(alignment: .leading, spacing: 10) {
                        if viewModel.notes.isEmpty {
                            Text("No secure notes saved")
                                .foregroundColor(.secondary)
                        } else {
                            ForEach(viewModel.notes) { note in
                                VStack(alignment: .leading, spacing: 5) {
                                    HStack {
                                        VStack(alignment: .leading) {
                                            Text(note.title)
                                                .font(.headline)
                                            Text(note.date.formatted())
                                                .font(.caption)
                                                .foregroundColor(.secondary)
                                        }
                                        
                                        Spacer()
                                        
                                        HStack(spacing: 10) {
                                            Button("Open") {
                                                Task {
                                                    if await viewModel.decryptNote(id: note.id) {
                                                        if let decrypted = viewModel.decryptedNotes[note.id] {
                                                            selectedNoteId = note.id
                                                            noteTitle = note.title
                                                            noteContent = decrypted
                                                        }
                                                    }
                                                }
                                            }
                                            .buttonStyle(.borderless)
                                            
                                            Button("Delete") {
                                                Task {
                                                    await viewModel.deleteNote(id: note.id)
                                                }
                                            }
                                            .buttonStyle(.borderless)
                                            .tint(.red)
                                        }
                                    }
                                    
                                    if let decrypted = viewModel.decryptedNotes[note.id] {
                                        Text(decrypted)
                                            .font(.caption)
                                            .lineLimit(3)
                                            .padding()
                                            .background(Color.gray.opacity(0.1))
                                            .cornerRadius(8)
                                    }
                                }
                                .padding(.vertical, 5)
                                Divider()
                            }
                        }
                    }
                }
                
                GroupBox("Security Features") {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("• Notes encrypted with Secure Enclave")
                        Text("• Biometric authentication required")
                        Text("• Each note has unique encryption")
                        Text("• Metadata stored separately")
                        Text("• Secure deletion")
                    }
                    .font(.caption)
                }
            }
            .padding()
        }
        .navigationTitle("Secure Notes")
        .navigationBarTitleDisplayMode(.inline)
        .alert("Status", isPresented: $viewModel.showAlert) {
            Button("OK") { }
        } message: {
            Text(viewModel.alertMessage)
        }
        .task {
            await viewModel.loadNotes()
        }
    }
}
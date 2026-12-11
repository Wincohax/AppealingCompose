//
//  XComposeFileTab.swift
//  AppealingCompose
//

import SwiftUI
import UniformTypeIdentifiers

struct XComposeFileTab: View {
    var body: some View {
        SettingsPage(title: "XCompose File") {
            SettingsSection(title: "Imported File") {
                XComposeImportRow()
            }

            SettingsSection(title: "How It Works") {
                SettingsRow("Loaded on Top of the Defaults", subtitle: "Sequences from your file override the built-in ones, and your custom combinations override both.") {
                    Image(systemName: "square.3.layers.3d")
                        .font(.system(size: 20))
                        .foregroundStyle(.secondary)
                }
                SettingsRow("Saved Copy", subtitle: "AppealingCompose keeps its own copy of the file. Import it again after you edit it.") {
                    Image(systemName: "doc.on.doc")
                        .font(.system(size: 20))
                        .foregroundStyle(.secondary)
                }
                SettingsRow("Includes", subtitle: "include \"%L\" is supported. Other included files may not be readable from the sandbox.") {
                    Image(systemName: "link")
                        .font(.system(size: 20))
                        .foregroundStyle(.secondary)
                }
            }
        }
    }
}

struct XComposeImportRow: View {
    @EnvironmentObject var manager: ComposeKeyManager

    @State private var isImporting: Bool = false
    @State private var importError: String? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let fileName = manager.userComposeFileName {
                SettingsRow("\(fileName)", subtitle: "\(manager.userComposeSequenceCount) sequences loaded") {
                    HStack(spacing: 8) {
                        Button("Remove", role: .destructive) {
                            withAnimation(.snappy) {
                                manager.removeComposeFile()
                            }
                        }
                        .buttonStyle(.glass)
                        Button("Replace…") {
                            startImport()
                        }
                        .buttonStyle(.glass)
                    }
                }
            } else {
                SettingsRow("No File Imported", subtitle: "Import an XCompose file to add its sequences.") {
                    Button {
                        startImport()
                    } label: {
                        Label("Import…", systemImage: "square.and.arrow.down")
                    }
                    .buttonStyle(.glassProminent)
                }
            }

            if let importError {
                Text(importError)
                    .font(.caption)
                    .foregroundStyle(.red)
            }
        }
        .fileImporter(isPresented: $isImporting, allowedContentTypes: [.item]) { result in
            do {
                try manager.importComposeFile(from: result.get())
            } catch {
                importError = "Couldn't import file: \(error.localizedDescription)"
            }
        }
    }

    private func startImport() {
        importError = nil
        isImporting = true
    }
}

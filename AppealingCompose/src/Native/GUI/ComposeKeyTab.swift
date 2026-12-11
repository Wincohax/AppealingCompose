//
//  ComposeKeyTab.swift
//  AppealingCompose
//

import SwiftUI

struct ComposeKeyTab: View {
    var body: some View {
        SettingsPage(title: "Compose Key") {
            ActiveKeyHero()

            SettingsSection(title: "Trigger Key") {
                ComposeKeyPickerRow()
                CustomKeyCodeRow()
            }

            SettingsSection(title: "While Composing") {
                SettingsRow("Cancel a Sequence", subtitle: "Stop composing without typing anything.") {
                    HStack(spacing: 6) {
                        KeyCap(label: "⌫")
                        Text("or")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        KeyCap(label: "esc")
                    }
                }
                SettingsRow("Shortcuts", subtitle: "Command shortcuts like ⌘C or ⌘V cancel the sequence and go through to the app.") {
                    KeyCap(label: "⌘")
                }
            }
        }
    }
}

// Shows the compose key that's active right now
struct ActiveKeyHero: View {
    @EnvironmentObject var manager: ComposeKeyManager

    var body: some View {
        let keyCode = manager.selectedKeyCode
        let name = manager.presetKeys.first { $0.keyCode == keyCode }?.name ?? "Custom Keycode (\(KeyCodeFormat.hex(keyCode)))"

        HStack(spacing: 18) {
            ComposeLogoTile(size: 56)

            VStack(alignment: .leading, spacing: 4) {
                Text("Active Compose Key")
                    .font(.system(size: 12, weight: .semibold))
                    .textCase(.uppercase)
                    .kerning(0.6)
                    .foregroundStyle(.secondary)
                Text(name)
                    .font(.system(size: 20, weight: .bold))
                    .contentTransition(.opacity)
                Text("Press it, then type a sequence like  a '  →  á")
                    .font(.system(size: 13))
                    .foregroundStyle(.secondary)
            }

            Spacer(minLength: 0)

            Text(KeyCodeFormat.symbol(keyCode))
                .font(.system(size: 26, weight: .medium, design: .rounded))
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .contentTransition(.opacity)
                .padding(8)
                .frame(width: 64, height: 64)
                .glassEffect(.regular, in: .rect(cornerRadius: 16))
        }
        .settingsCard()
        .animation(.snappy, value: keyCode)
    }
}

struct ComposeKeyPickerRow: View {
    @EnvironmentObject var manager: ComposeKeyManager

    private var isPreset: Bool {
        manager.presetKeys.contains { $0.keyCode == manager.selectedKeyCode }
    }

    var body: some View {
        SettingsRow("Compose Key", subtitle: "The key you press before typing a sequence.") {
            Picker("Compose Key", selection: $manager.selectedKeyCode) {
                ForEach(manager.presetKeys) { option in
                    Text(option.name).tag(option.keyCode)
                }
                // keeps the menu showing a keycode set from the field below
                if !isPreset {
                    Divider()
                    Text("Custom (\(KeyCodeFormat.hex(manager.selectedKeyCode)))").tag(manager.selectedKeyCode)
                }
            }
            .labelsHidden()
            .pickerStyle(.menu)
            .frame(width: 230)
        }
    }
}

struct CustomKeyCodeRow: View {
    @EnvironmentObject var manager: ComposeKeyManager
    @State private var keyCodeInput: String = ""

    private var parsedKeyCode: Int? {
        KeyCodeFormat.parse(keyCodeInput)
    }

    var body: some View {
        SettingsRow("Custom Keycode", subtitle: "Any macOS virtual keycode, in hex (0x3D) or decimal (61).") {
            HStack(spacing: 8) {
                TextField("0x3A", text: $keyCodeInput)
                    .textFieldStyle(.roundedBorder)
                    .frame(width: 110)
                    .onSubmit(apply)

                Button("Apply", action: apply)
                    .buttonStyle(.glass)
                    .disabled(parsedKeyCode == nil)
            }
        }
    }

    private func apply() {
        guard let code = parsedKeyCode else { return }
        manager.setKey(code)
        keyCodeInput = ""
    }
}

// Small physical-looking key
struct KeyCap: View {
    let label: String

    var body: some View {
        Text(label)
            .font(.system(size: 13, weight: .medium, design: .rounded))
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .frame(minWidth: 28)
            .background(
                LinearGradient(colors: [.primary.opacity(0.12), .primary.opacity(0.06)], startPoint: .top, endPoint: .bottom),
                in: RoundedRectangle(cornerRadius: 7, style: .continuous)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 7, style: .continuous)
                    .strokeBorder(.primary.opacity(0.12))
            )
            .shadow(color: .black.opacity(0.18), radius: 0, y: 1.5)
    }
}

enum KeyCodeFormat {
    static func hex(_ keyCode: Int) -> String {
        "0x" + String(keyCode, radix: 16, uppercase: true)
    }

    // Symbol drawn on the hero key
    static func symbol(_ keyCode: Int) -> String {
        switch keyCode {
        case 0x3A, 0x3D: return "⌥"
        case 0x36, 0x37: return "⌘"
        case 0x3B, 0x3E: return "⌃"
        case 0x39: return "⇪"
        case 0x0A: return "§"
        default: return hex(keyCode)
        }
    }

    // Accepts "0x3A" or "58"
    static func parse(_ text: String) -> Int? {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        let code = trimmed.lowercased().hasPrefix("0x") ? Int(trimmed.dropFirst(2), radix: 16) : Int(trimmed)
        guard let code, code > 0 else { return nil }
        return code
    }
}

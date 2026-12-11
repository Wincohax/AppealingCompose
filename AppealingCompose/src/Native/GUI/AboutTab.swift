//
//  AboutTab.swift
//  AppealingCompose
//

import SwiftUI

struct AboutTab: View {
    var body: some View {
        SettingsPage(title: "About") {
            AppIdentityCard()

            SettingsSection(title: "Setup") {
                VStack(alignment: .leading, spacing: 14) {
                    StepRow(number: 1, text: "Open System Settings → Keyboard → Text Input.")
                    StepRow(number: 2, text: "Click 'Edit…' next to Input Sources, then click '+' to add a new source.")
                    StepRow(number: 3, text: "Select 'English' and add 'AppealingCompose' from the list.")
                    StepRow(number: 4, text: "Switch to AppealingCompose from the menu bar or with the 🌐 Fn key.")
                }
                .settingsCard()
            }

            SettingsSection(title: "Features") {
                FeatureRow(icon: "bolt.fill", title: "C++ Composing Engine", desc: "Trie-based sequence matching that knows right away when a sequence can't exist")
                FeatureRow(icon: "doc.text.magnifyingglass", title: "Standard X11 Compose File", desc: "Thousands of Unicode sequences, plus your own XCompose file")
                FeatureRow(icon: "slider.horizontal.3", title: "Configurable", desc: "Custom trigger key and your own combinations")
                FeatureRow(icon: "menubar.rectangle", title: "Lives in the Menu Bar", desc: "Lightweight and hidden from the Dock")
            }

            VStack(spacing: 4) {
                Text("Released under the GPLv3 License")
                Text("© 2026 Wincohax")
                    .foregroundStyle(.tertiary)
            }
            .font(.caption)
            .foregroundStyle(.secondary)
            .frame(maxWidth: .infinity)
        }
    }
}

struct AppIdentityCard: View {
    var body: some View {
        HStack(spacing: 18) {
            ComposeLogoTile(size: 64)

            VStack(alignment: .leading, spacing: 4) {
                Text("AppealingCompose")
                    .font(.system(size: 20, weight: .bold))
                Text("X11/Wayland-like Compose key input method for macOS")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .settingsCard()
    }
}

// The compose key symbol drawn in the text color on a quiet tile
struct ComposeLogoTile: View {
    let size: CGFloat

    var body: some View {
        Image("ComposeIcon")
            .renderingMode(.template)
            .resizable()
            .aspectRatio(contentMode: .fit)
            .foregroundStyle(.primary)
            .frame(width: size * 0.55, height: size * 0.55)
            .frame(width: size, height: size)
            .background(.primary.opacity(0.06), in: RoundedRectangle(cornerRadius: size * 0.26, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: size * 0.26, style: .continuous)
                    .strokeBorder(.primary.opacity(0.1))
            )
            .accessibilityHidden(true)
    }
}

struct StepRow: View {
    let number: Int
    let text: LocalizedStringKey

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Text(number, format: .number)
                .font(.caption.bold())
                .foregroundStyle(.white)
                .frame(width: 22, height: 22)
                .background(Color.accentColor, in: Circle())
            Text(text)
                .font(.system(size: 13))
        }
    }
}

struct FeatureRow: View {
    let icon: String
    let title: LocalizedStringKey
    let desc: LocalizedStringKey

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundStyle(Color.accentColor)
                .frame(width: 24)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 14, weight: .semibold))
                Text(desc)
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
        .settingsCard(padding: 16)
    }
}

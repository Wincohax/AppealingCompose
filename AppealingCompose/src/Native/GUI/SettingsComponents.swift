//
//  SettingsComponents.swift
//  AppealingCompose
//
//  Shared building blocks for the settings pages: a page with a title header and Done footer,
//  titled sections, and card rows with a title/subtitle on the left and a control on the right.
//
//  Liquid Glass goes on the navigation layer (header/footer bars, buttons), the cards stay solid
//  so the content underneath is easy to read.
//

import SwiftUI

// Full page: content scrolls under a glass header and footer
struct SettingsPage<Content: View>: View {
    let title: LocalizedStringKey
    @ViewBuilder let content: Content

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                content
            }
            .padding(.horizontal, 30)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        // bars inset the scroll view and blur the content passing beneath them
        .safeAreaBar(edge: .top) {
            SettingsPageHeader(title: title)
        }
        .safeAreaBar(edge: .bottom) {
            SettingsPageFooter()
        }
        .scrollEdgeEffectStyle(.soft, for: .all)
    }
}

struct SettingsPageHeader: View {
    let title: LocalizedStringKey

    var body: some View {
        HStack {
            Text(title)
                .font(.system(size: 28, weight: .bold))

            Spacer()

            Button {
                StatusBarManager.shared.closeSettings()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 12, weight: .bold))
                    .frame(width: 18, height: 18)
            }
            .buttonStyle(.glass)
            .buttonBorderShape(.circle)
            .keyboardShortcut(.cancelAction)
            .help("Close")
        }
        .padding(.horizontal, 30)
        .padding(.top, 28)
        .padding(.bottom, 14)
    }
}

struct SettingsPageFooter: View {
    var body: some View {
        HStack {
            Spacer()
            Button {
                StatusBarManager.shared.closeSettings()
            } label: {
                Text("Done")
                    .padding(.horizontal, 10)
            }
            .buttonStyle(.glassProminent)
            .controlSize(.large)
        }
        .padding(.horizontal, 30)
        .padding(.vertical, 16)
    }
}

// "Startup"-style group: a gray heading followed by its cards
struct SettingsSection<Content: View>: View {
    let title: LocalizedStringKey
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.system(size: 13, weight: .semibold))
                .textCase(.uppercase)
                .kerning(0.6)
                .foregroundStyle(.secondary)
                .padding(.leading, 4)

            content
        }
    }
}

// Card with a title and description on the left and any control on the right
struct SettingsRow<Accessory: View>: View {
    let title: LocalizedStringKey
    let subtitle: LocalizedStringKey?
    @ViewBuilder let accessory: Accessory

    init(_ title: LocalizedStringKey, subtitle: LocalizedStringKey? = nil, @ViewBuilder accessory: () -> Accessory) {
        self.title = title
        self.subtitle = subtitle
        self.accessory = accessory()
    }

    var body: some View {
        HStack(spacing: 20) {
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 14, weight: .semibold))
                if let subtitle {
                    Text(subtitle)
                        .font(.system(size: 12))
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .frame(maxWidth: 340, alignment: .leading)

            Spacer(minLength: 0)

            accessory
        }
        .settingsCard()
    }
}

// Plain window background behind the glass sidebar
struct SettingsBackdrop: View {
    var body: some View {
        Color(nsColor: .windowBackgroundColor)
            .ignoresSafeArea()
    }
}

extension View {
    // Rounded card with a faint top highlight, like a sheet of frosted plastic
    func settingsCard(padding: CGFloat = 20) -> some View {
        self
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.background.secondary.opacity(0.7), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(
                        LinearGradient(colors: [.white.opacity(0.14), .white.opacity(0.03)], startPoint: .top, endPoint: .bottom)
                    )
            )
            .shadow(color: .black.opacity(0.12), radius: 8, y: 3)
    }
}

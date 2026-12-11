//
//  SettingsView.swift
//  AppealingCompose
//

import SwiftUI

public enum SettingsTab: String, CaseIterable, Identifiable {
    case composeKey = "Compose Key"
    case customCombinations = "Combinations"
    case xcomposeFile = "XCompose File"
    case about = "About"

    public var id: String { rawValue }

    var iconName: String {
        switch self {
        case .composeKey: return "keyboard"
        case .customCombinations: return "plus.square.on.square"
        case .xcomposeFile: return "doc.text"
        case .about: return "info.circle"
        }
    }
}

public struct SettingsView: View {
    @State private var selectedTab: SettingsTab

    public init(initialTab: SettingsTab = .composeKey) {
        _selectedTab = State(initialValue: initialTab)
    }

    public var body: some View {
        HStack(spacing: 0) {
            SettingsSidebar(selectedTab: $selectedTab)
                .frame(width: 236)
                .padding(10)

            SettingsDetail(tab: selectedTab)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(minWidth: 840, minHeight: 600)
        .background(SettingsBackdrop())
        .ignoresSafeArea()
        .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("SelectSettingsTab"))) { note in
            if let tab = note.object as? SettingsTab {
                selectedTab = tab
            }
        }
    }
}

struct SettingsDetail: View {
    let tab: SettingsTab

    var body: some View {
        Group {
            switch tab {
            case .composeKey:
                ComposeKeyTab()
            case .customCombinations:
                CustomCombinationsTab()
            case .xcomposeFile:
                XComposeFileTab()
            case .about:
                AboutTab()
            }
        }
        // new identity per tab so switching pages fades/slides instead of morphing
        .id(tab)
        .transition(.opacity.combined(with: .offset(y: 10)))
    }
}

// Floating Liquid Glass panel, like the macOS 26 sidebars
struct SettingsSidebar: View {
    @Binding var selectedTab: SettingsTab
    @Namespace private var selection

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Settings")
                .font(.system(size: 20, weight: .bold))
                .padding(.horizontal, 12)
                .padding(.top, 34)
                .padding(.bottom, 14)

            ForEach(SettingsTab.allCases) { tab in
                SidebarItem(tab: tab, isSelected: selectedTab == tab, selection: selection) {
                    withAnimation(.snappy(duration: 0.3)) {
                        selectedTab = tab
                    }
                }
            }

            Spacer()

            SidebarVersionInfo()
                .padding(12)
        }
        .padding(.horizontal, 10)
        .frame(maxHeight: .infinity)
        .glassEffect(.regular, in: .rect(cornerRadius: 22))
    }
}

struct SidebarItem: View {
    let tab: SettingsTab
    let isSelected: Bool
    let selection: Namespace.ID
    let action: () -> Void

    @State private var isHovering = false

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: tab.iconName)
                    .font(.system(size: 15, weight: .medium))
                    .symbolVariant(isSelected ? .fill : .none)
                    .frame(width: 24)
                Text(LocalizedStringKey(tab.rawValue))
                    .font(.system(size: 14, weight: isSelected ? .semibold : .regular))
                Spacer()
            }
            .foregroundStyle(isSelected ? AnyShapeStyle(.white) : AnyShapeStyle(.primary))
            .padding(.horizontal, 12)
            .padding(.vertical, 9)
            .background {
                if isSelected {
                    // one highlight that slides between items
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(Color.accentColor.gradient)
                        .shadow(color: Color.accentColor.opacity(0.35), radius: 6, y: 2)
                        .matchedGeometryEffect(id: "selection", in: selection)
                } else if isHovering {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(.primary.opacity(0.06))
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { isHovering = $0 }
    }
}

struct SidebarVersionInfo: View {
    private let appVersion = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0"
    private let buildNumber = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Version \(appVersion)")
                .fontWeight(.semibold)
            Text("Build \(buildNumber)")
            Text("X11 Compose for macOS")
        }
        .font(.system(size: 12))
        .foregroundStyle(.secondary)
    }
}

//
//  CustomCombinationsTab.swift
//  AppealingCompose
//

import SwiftUI

struct CustomCombinationsTab: View {
    @EnvironmentObject var manager: ComposeKeyManager

    @State private var searchText: String = ""
    @State private var isAddingNew: Bool = false

    var body: some View {
        SettingsPage(title: "Combinations") {
            SettingsSection(title: "Your Combinations") {
                CombinationsToolbar(searchText: $searchText) {
                    isAddingNew = true
                }

                if manager.customCombinations.isEmpty {
                    EmptyCombinationsCard()
                } else {
                    CombinationsList(combinations: manager.customCombinations, searchText: searchText) { combo in
                        withAnimation(.snappy) {
                            manager.deleteCombination(combo)
                        }
                    }
                }
            }
        }
        .sheet(isPresented: $isAddingNew) {
            AddCombinationSheet()
        }
    }
}

struct CombinationsToolbar: View {
    @Binding var searchText: String
    let onAdd: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(.secondary)
                TextField("Search combinations", text: $searchText)
                    .textFieldStyle(.plain)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 9)
            .glassEffect(.regular, in: .capsule)

            Button(action: onAdd) {
                Label("Add Combination", systemImage: "plus")
            }
            .buttonStyle(.glassProminent)
            .controlSize(.large)
        }
    }
}

struct CombinationsList: View {
    let combinations: [CustomCombination]
    let searchText: String
    let onDelete: (CustomCombination) -> Void

    private var filtered: [CustomCombination] {
        guard !searchText.isEmpty else { return combinations }
        return combinations.filter {
            $0.outputChar.contains(searchText) ||
            $0.sequenceTokens.joined(separator: " ").localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {
        LazyVStack(spacing: 10) {
            ForEach(filtered) { combo in
                CombinationRow(combination: combo) {
                    onDelete(combo)
                }
                .transition(.scale(scale: 0.95).combined(with: .opacity))
            }
        }
    }
}

struct CombinationRow: View {
    let combination: CustomCombination
    let onDelete: () -> Void

    var body: some View {
        HStack(spacing: 16) {
            Text(combination.outputChar)
                .font(.system(size: 22, weight: .semibold))
                .frame(width: 46, height: 46)
                .background(Color.accentColor.opacity(0.14), in: RoundedRectangle(cornerRadius: 12, style: .continuous))

            HStack(spacing: 6) {
                KeyCap(label: "Compose")
                // tokens can repeat ("= ="), so they're identified by position
                ForEach(Array(combination.sequenceTokens.enumerated()), id: \.offset) { _, token in
                    Image(systemName: "chevron.right")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundStyle(.tertiary)
                    KeyCap(label: token)
                }
            }

            Spacer()

            Button(action: onDelete) {
                Image(systemName: "trash")
                    .foregroundStyle(.red.opacity(0.85))
            }
            .buttonStyle(.plain)
            .help("Delete combination")
        }
        .settingsCard(padding: 14)
    }
}

struct EmptyCombinationsCard: View {
    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: "character.book.closed")
                .font(.system(size: 36))
                .foregroundStyle(.tertiary)
            Text("No Custom Combinations Yet")
                .font(.headline)
            Text("Add your own sequences, they take priority over the built-in ones.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.vertical, 24)
        .frame(maxWidth: .infinity)
        .settingsCard()
    }
}

struct AddCombinationSheet: View {
    @EnvironmentObject var manager: ComposeKeyManager
    @Environment(\.dismiss) private var dismiss

    @State private var tokensInput: String = ""
    @State private var resultInput: String = ""
    @State private var errorMessage: String? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Add Combination")
                .font(.system(size: 20, weight: .bold))

            VStack(alignment: .leading, spacing: 6) {
                Text("Key Sequence")
                    .font(.system(size: 13, weight: .semibold))
                Text("Space-separated characters or keysym names, e.g. '= =' or 'minus greater'.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                TextField("= =", text: $tokensInput)
                    .textFieldStyle(.roundedBorder)
            }

            VStack(alignment: .leading, spacing: 6) {
                Text("Output")
                    .font(.system(size: 13, weight: .semibold))
                Text("What gets typed when the sequence is complete.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                TextField("≡", text: $resultInput)
                    .textFieldStyle(.roundedBorder)
            }

            if let errorMessage {
                Text(errorMessage)
                    .font(.caption)
                    .foregroundStyle(.red)
            }

            HStack {
                Spacer()
                Button("Cancel") { dismiss() }
                    .buttonStyle(.glass)
                    .keyboardShortcut(.cancelAction)
                Button("Save", action: save)
                    .buttonStyle(.glassProminent)
                    .keyboardShortcut(.defaultAction)
            }
        }
        .padding(24)
        .frame(width: 440)
    }

    private func save() {
        let rawTokens = tokensInput.trimmingCharacters(in: .whitespacesAndNewlines)
        let result = resultInput.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !rawTokens.isEmpty else {
            errorMessage = "Please enter a key sequence."
            return
        }
        guard !result.isEmpty else {
            errorMessage = "Please enter an output character."
            return
        }

        let tokenList = rawTokens.components(separatedBy: .whitespaces).filter { !$0.isEmpty }
        manager.addCombination(tokens: tokenList, outputChar: result)
        dismiss()
    }
}

//
//  ClipboardHistoryView.swift
//  clipboard
//
//  Created by timi on 2026-01-30.
//

import SwiftUI

struct ClipboardHistoryView: View {
    @ObservedObject var clipboardManager: ClipboardManager
    @StateObject private var launchAtLoginManager = LaunchAtLoginManager()
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text("Clipboard History")
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Spacer()
                
                if !clipboardManager.items.isEmpty {
                    Button(action: {
                        clipboardManager.clearAll()
                    }) {
                        Text("Clear All")
                            .font(.system(size: 12))
                            .foregroundColor(.red.opacity(0.8))
                    }
                    .buttonStyle(.plain)
                    .help("Clear all clipboard history")
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Color(nsColor: .windowBackgroundColor))
            
            Divider()
            
            // Content
            if clipboardManager.items.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "doc.on.clipboard")
                        .font(.system(size: 40))
                        .foregroundColor(.secondary.opacity(0.5))
                    
                    Text("No clipboard history")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    Text("Copy something to get started")
                        .font(.caption)
                        .foregroundColor(.secondary.opacity(0.7))
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding()
            } else {
                ScrollView {
                    LazyVStack(spacing: 2) {
                        ForEach(clipboardManager.items) { item in
                            ClipboardItemRow(
                                item: item,
                                onCopy: {
                                    clipboardManager.copyItem(item)
                                    showCopiedFeedback()
                                },
                                onDelete: {
                                    withAnimation(.easeOut(duration: 0.2)) {
                                        clipboardManager.deleteItem(item)
                                    }
                                }
                            )
                        }
                    }
                    .padding(.vertical, 8)
                }
            }
            
            Divider()
            
            // Footer
            HStack {
                Text("\(clipboardManager.items.count) items")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Spacer()
                
                Toggle("Launch at Login", isOn: $launchAtLoginManager.isEnabled)
                    .toggleStyle(.checkbox)
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Spacer()
                
                Button("Quit") {
                    NSApplication.shared.terminate(nil)
                }
                .buttonStyle(.plain)
                .font(.caption)
                .foregroundColor(.secondary)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(Color(nsColor: .windowBackgroundColor))
        }
        .frame(width: 320, height: 400)
        .background(Color(nsColor: .controlBackgroundColor))
    }
    
    private func showCopiedFeedback() {
        // Visual feedback could be enhanced with notifications
        // For now, the item moving to top provides feedback
    }
}

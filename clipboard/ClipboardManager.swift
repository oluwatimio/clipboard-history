//
//  ClipboardManager.swift
//  clipboard
//
//  Created by timi on 2026-01-30.
//

import Foundation
import AppKit
import Combine

@MainActor
class ClipboardManager: ObservableObject {
    @Published private(set) var items: [ClipboardItem] = []
    
    private var timer: Timer?
    private var lastChangeCount: Int = 0
    private let maxItems = 50
    private let userDefaultsKey = "clipboardHistory"
    
    init() {
        loadHistory()
        startMonitoring()
    }
    
    deinit {
        timer?.invalidate()
    }
    
    // MARK: - Monitoring
    
    private func startMonitoring() {
        lastChangeCount = NSPasteboard.general.changeCount
        
        timer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.checkClipboard()
            }
        }
    }
    
    private func checkClipboard() {
        let pasteboard = NSPasteboard.general
        let currentChangeCount = pasteboard.changeCount
        
        guard currentChangeCount != lastChangeCount else { return }
        lastChangeCount = currentChangeCount
        
        guard let content = pasteboard.string(forType: .string),
              !content.isEmpty else { return }
        
        // Don't add duplicates of the most recent item
        if let firstItem = items.first, firstItem.content == content {
            return
        }
        
        // Remove any existing duplicate
        items.removeAll { $0.content == content }
        
        // Add new item at the beginning
        let newItem = ClipboardItem(content: content)
        items.insert(newItem, at: 0)
        
        // Trim to max items
        if items.count > maxItems {
            items = Array(items.prefix(maxItems))
        }
        
        saveHistory()
    }
    
    // MARK: - Actions
    
    func copyItem(_ item: ClipboardItem) {
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(item.content, forType: .string)
        lastChangeCount = pasteboard.changeCount
        
        // Move item to top
        if let index = items.firstIndex(where: { $0.id == item.id }) {
            items.remove(at: index)
            let updatedItem = ClipboardItem(content: item.content)
            items.insert(updatedItem, at: 0)
            saveHistory()
        }
    }
    
    func deleteItem(_ item: ClipboardItem) {
        items.removeAll { $0.id == item.id }
        saveHistory()
    }
    
    func clearAll() {
        items.removeAll()
        saveHistory()
    }
    
    // MARK: - Persistence
    
    private func saveHistory() {
        if let encoded = try? JSONEncoder().encode(items) {
            UserDefaults.standard.set(encoded, forKey: userDefaultsKey)
        }
    }
    
    private func loadHistory() {
        guard let data = UserDefaults.standard.data(forKey: userDefaultsKey),
              let decoded = try? JSONDecoder().decode([ClipboardItem].self, from: data) else {
            return
        }
        items = decoded
    }
}

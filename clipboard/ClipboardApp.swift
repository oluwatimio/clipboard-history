//
//  ClipboardApp.swift
//  clipboard
//
//  Created by timi on 2026-01-30.
//

import SwiftUI

@main
struct ClipboardApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    var body: some Scene {
        // Empty settings scene - we use the menu bar popover instead
        Settings {
            EmptyView()
        }
    }
}

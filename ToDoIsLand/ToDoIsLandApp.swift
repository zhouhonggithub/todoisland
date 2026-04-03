//
//  ToDoIsLandApp.swift
//  ToDoIsLand
//
//  Created by 周宏 on 2026/4/2.
//

import SwiftUI

@main
struct ToDoIsLandApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        Settings { EmptyView() }
    }
}

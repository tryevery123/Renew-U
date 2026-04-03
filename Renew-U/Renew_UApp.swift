//
//  Renew_UApp.swift
//  Renew-U
//
//  Created by Fred Dongho on 6/12/25.
//

import SwiftUI

@main
struct Renew_UApp: App {
    @AppStorage("isDarkMode") private var isDarkMode = false
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(isDarkMode ? .dark : .light)
        }
    }
}

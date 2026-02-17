//
//  PhoneXYZApp.swift
//  PhoneXYZ
//
//  Created by Lindsey Kartvedt on 2/16/26.
//

import SwiftUI
import SwiftData

@main
struct PhoneXYZApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
                .preferredColorScheme(.light)
        }
        .modelContainer(for: [ScamReportRecord.self])
    }
}



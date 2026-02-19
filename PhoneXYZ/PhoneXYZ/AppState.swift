//
//  AppState.swift
//  PhoneXYZ
//
//  Created by Lindsey Kartvedt on 2/16/26.
//


import SwiftUI
import Combine

final class AppState: ObservableObject {
    enum Tab: Hashable {
        case lookup, report, impact
    }

    @Published var selectedTab: Tab = .lookup
}

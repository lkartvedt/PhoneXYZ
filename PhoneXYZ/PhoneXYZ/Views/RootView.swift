//
//  RootView.swift
//  PhoneXYZ
//
//  Created by Lindsey Kartvedt on 2/16/26.
//

import SwiftUI

struct RootView: View {
    @StateObject private var sub = SubscriptionManager()
    @StateObject private var appState = AppState()

    private let client = NumverifyClient(
        proxyBaseURL: URL(string: "https://numverifykey.lindseykartvedt.workers.dev/lookup")!
    )

    var body: some View {
        Group {
            if sub.isLoading {
                VStack(spacing: 16) {
                    ProgressView()
                    Text("Loading…").font(.title3)
                }
                .padding()

            } else if sub.hasActiveSubscription {
                TabView(selection: $appState.selectedTab) {
                    LookupView(client: client)
                        .tabItem { Label("look_up_title", systemImage: "magnifyingglass") }
                        .tag(AppState.Tab.lookup)

                    ReportWebFlowView(calledFromNumber: nil, context: .reportTab)
                        .tabItem { Label("Report", systemImage: "exclamationmark.bubble") }
                        .tag(AppState.Tab.report)

                    ImpactView()
                        .tabItem { Label("Impact", systemImage: "heart.fill") }
                        .tag(AppState.Tab.impact)
                }
                .environmentObject(appState)

            } else {
                PaywallView()
            }
        }
        .environmentObject(sub)
        .onAppear { sub.start() }
        .preferredColorScheme(.light)
    }
}

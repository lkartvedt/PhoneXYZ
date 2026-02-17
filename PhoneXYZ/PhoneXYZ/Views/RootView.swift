//
//  RootView.swift
//  PhoneXYZ
//
//  Created by Lindsey Kartvedt on 2/16/26.
//

import SwiftUI

struct RootView: View {
    @StateObject private var sub = SubscriptionManager()

    private let client = NumverifyClient(
        proxyBaseURL: URL(string: "https://numverifykey.lindseykartvedt.workers.dev/lookup")!
    )

    var body: some View {
        Group {
            if sub.isLoading {
                VStack(spacing: 16) {
                    ProgressView()
                    Text("Loading…")
                        .font(.title3)
                }
                .padding()

            } else if sub.hasActiveSubscription {
                TabView {
                    LookupView(client: client)
                        .tabItem { Label("Lookup", systemImage: "magnifyingglass") }
                    
                    ReportWebFlowView(calledFromNumber: nil, context: .reportTab)
                        .tabItem { Label("Report", systemImage: "exclamationmark.bubble") }

                    ImpactView()
                        .tabItem { Label("Impact", systemImage: "heart.fill") }
                }

            } else {
                PaywallView()
            }
        }
        .environmentObject(sub)
        .onAppear { sub.start() }
    }
}

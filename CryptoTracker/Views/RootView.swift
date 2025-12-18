//
//  RootView.swift
//  CryptoTracker
//
//  Created by Nar Rasaily on 12/14/25.
//

import SwiftUI

struct RootView: View {
    
    @StateObject private var vm = CryptoVM()
    
    var body: some View {
        TabView {
            HoldingListView()
                .tabItem { Label("Holdings", systemImage: "chart.line.uptrend.xyaxis")}
                .environmentObject(vm)
            
            WatchlistView()
                .tabItem { Label("Watchlist", systemImage: "list.bullet") }
                .environmentObject(vm)
        }
        .task {vm.startRefreshLoop()}
        .onDisappear {vm.stopRefreshLoop()}
    }
}

//
//  WatchListView.swift
//  CryptoTracker
//
//  Created by Nar Rasaily on 12/14/25.
//
import SwiftUI

struct WatchlistView: View {
    
    @EnvironmentObject var vm: CryptoVM
    @State private var newSymbol: String = ""
    
    var body: some View {
        NavigationStack {
            List {
                Section("Add Symbol (max 4)") {
                    HStack {
                        TextField("e.g. BTC", text: $newSymbol)
                            .textInputAutocapitalization(.characters)
                            .autocorrectionDisabled(true)
                        Button("Add") { add() }.disabled(!canAdd)
                    }
                    Text("Current: \(vm.symbols.joined(separator: ", "))")
                        .font(.footnote).foregroundStyle(.secondary)
                }
                Section("Manage") {
                    ForEach(vm.symbols, id: \.self) { s in
                        HStack {
                            Text(s).font(.headline)
                            Spacer()
                            Button(role: .destructive) { remove(s) } label: { Image(systemName: "trash")}
                        }
                    }
                }
            }
            .navigationTitle("Watchlist")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Refresh Now") { Task { await vm.refreshAll() } }
                
                }
            }
        }
    }
    private var canAdd: Bool {
        let s = newSymbol
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .uppercased()
        return !s.isEmpty && vm.symbols.count < 4 && !vm.symbols.contains(s)
    }
    
    private func remove(_ s: String) {
        if let i = vm.symbols.firstIndex(of: s) {
            vm.symbols.remove(at: i)
            vm.saveWatchlist()
        }
    }
    
    
    private func add() {
        let s = newSymbol
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .uppercased()
        guard !s.isEmpty else { return }
        
        vm.symbols.append(s);
        vm.saveWatchlist();
        newSymbol = ""
    }
}

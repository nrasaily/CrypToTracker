//
//  HoldingDTO.swift
//  CryptoTracker
//
//  Created by Nar Rasaily on 12/9/25.
//

import Foundation

// Portable schema used export/import. Separate from Core Data.

struct HoldingDTO: Codable, Hashable {
    var symbol: String
    var buyPrice: Double
        var buyAtISO: String
    var currentPrice: Double
    var currentAtISO: String?
    var note: String? = nil
    
    static func iso(_ date: Date) -> String {
        ISO8601DateFormatter().string(from: date)
    }
}

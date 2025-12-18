//
//  Mapping.swift
//  CryptoTracker
//
//  Created by Nar Rasaily on 12/10/25.
//

import CoreData

// MARK: - Core Data <-> DTO mapping

func makeDTOs(
    from holdings: [Holding],
    currentPrice: (String) -> (Double, Date)?
) -> [HoldingDTO] {
    holdings.compactMap { h in
        guard
            let symbol = h.symbol,
            let buyAt = h.buyAt
        else { return nil }
        
        let cur = currentPrice(symbol)
        return HoldingDTO(
            symbol: symbol,
            buyPrice: h.buyPrice,
            buyAtISO: HoldingDTO.iso(buyAt),
            currentPrice: cur?.0 ?? 0.0,
            currentAtISO: cur.map { HoldingDTO.iso($0.1) },
            note: h.note
        )
           // note: h.note)
    }
}

func upsertHolding(
    from dto: HoldingDTO,
    in ctx: NSManagedObjectContext
) {
    // merge key: symbol + buyAtISO
    let Formatter = ISO8601DateFormatter()
    let req: NSFetchRequest<Holding> = Holding.fetchRequest()
    if let buyAtDate = Formatter.date(from: dto.buyAtISO) {
        req.predicate = NSPredicate(
            format: "symbol == %@ AND buyAt == %@",
            dto.symbol,
            buyAtDate as NSDate
        )
    }
       
    req.fetchLimit = 1
    let existing = try? ctx.fetch(req).first
    let h = existing ?? Holding(context: ctx)
    
    if h.id == nil {
        h.id = UUID()
    }
     
    h.symbol = dto.symbol
    h.buyPrice = dto.buyPrice
    h.buyAt = Formatter.date(from: dto.buyAtISO)
    h.note = dto.note
}

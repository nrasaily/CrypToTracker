//
//  PricesAPI.swift
//  CryptoTracker
//
//  Created by Nar Rasaily on 12/8/25.
//

import Foundation

// MARK: - Prices API Protocol
protocol PricesAPI {
    func price(for symbol: String) async throws -> Double
    func prices(for symbols: [String]) async throws -> [String: Double]
}

// MARK: - URLRequest Helper
extension URLRequest {
    mutating func setBearer(_ token: String) {
        setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
    }
}

// MARK: - API Response Models
struct GetDataEnvelope: Decodable {
    let statusString: String?
    let statusBool: Bool?
    let error: String?
    let symbols: [Quote]?

    var isSuccess: Bool {
        if let s = statusString { return s.lowercased() == "success" }
        if let b = statusBool { return b }
        return false
    }

    enum CodingKeys: String, CodingKey {
        case status, symbols, error
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        statusString = try? c.decode(String.self, forKey: .status)
        statusBool   = try? c.decode(Bool.self, forKey: .status)
        error        = try? c.decode(String.self, forKey: .error)
        symbols      = try? c.decode([Quote].self, forKey: .symbols)
    }
}

struct Quote: Decodable {
    let symbol: String
    let last: Double

    enum CodingKeys: String, CodingKey {
        case symbol, last
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        symbol = try c.decode(String.self, forKey: .symbol)

        // Some APIs return last as String
        if let d = try? c.decode(Double.self, forKey: .last) {
            last = d
        } else {
            let s = try c.decode(String.self, forKey: .last)
            last = Double(s) ?? 0
        }
    }
}

// MARK: - Real API
struct FreeCryptoAPI: PricesAPI {

    private let baseURL = URL(string: "https://api.freecryptoapi.com")!
    private let path = "/v1/getData"

    private var token: String {
        Bundle.main.infoDictionary?["FREECRYPTO_API_KEY"] as? String ?? ""
    }

    // Multiple symbols
    func prices(for symbols: [String]) async throws -> [String: Double] {
        let joined = symbols.map { $0.uppercased() }.joined(separator: ",")

        var comps = URLComponents(
            url: baseURL.appendingPathComponent(path),
            resolvingAgainstBaseURL: false
        )!

        comps.queryItems = [
            URLQueryItem(name: "symbol", value: joined)
        ]

        guard let url = comps.url else {
            throw URLError(.badURL)
        }

        var req = URLRequest(url: url)
        req.timeoutInterval = 12
        req.setValue("application/json", forHTTPHeaderField: "Accept")
        req.setBearer(token)

        let (data, resp) = try await URLSession.shared.data(for: req)

        guard let http = resp as? HTTPURLResponse,
              (200..<300).contains(http.statusCode) else {
            let body = String(data: data, encoding: .utf8) ?? "No data"
            throw NSError(
                domain: "API",
                code: (resp as? HTTPURLResponse)?.statusCode ?? -1,
                userInfo: [NSLocalizedDescriptionKey: body]
            )
        }

        let env = try JSONDecoder().decode(GetDataEnvelope.self, from: data)

        guard env.isSuccess, let quotes = env.symbols else {
            throw NSError(
                domain: "API",
                code: -1,
                userInfo: [NSLocalizedDescriptionKey: env.error ?? "Unexpected response"]
            )
        }

        var out: [String: Double] = [:]
        for q in quotes {
            out[q.symbol.uppercased()] = q.last
        }

        return out
    }

    // Single symbol
    func price(for symbol: String) async throws -> Double {
        let dict = try await prices(for: [symbol])
        guard let value = dict[symbol.uppercased()] else {
            throw URLError(.cannotDecodeRawData)
        }
        return value
    }
}

// MARK: - Mock API (NO NETWORK / NO API KEY)
struct MockAPI: PricesAPI {

    func price(for symbol: String) async throws -> Double {
        let base: [String: Double] = [
            "BTC": 45123.45,
            "ETH": 2338.12,
            "XRP": 0.62,
            "SOL": 104.88
        ]
        return base[symbol.uppercased()] ?? Double.random(in: 1...50_000)
    }

    func prices(for symbols: [String]) async throws -> [String: Double] {
            var out: [String: Double] = [:]
            for s in symbols { out[s] = try await price(for: s) }
            return out
        }
}

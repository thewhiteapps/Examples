//
//  ASO_market_Demo_SwiftUIApp.swift
//  ASO.market Demo SwiftUI
//
//  Created by admin on 11.01.2026.
//

import SwiftUI

@main
struct ASO_market_Demo_SwiftUIApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .onOpenURL { url in
                    guard let id = URLComponents(url: url, resolvingAgainstBaseURL: true)?
                        .queryItems?.first(where: { $0.name == "id" })?.value else { return }
                    sendToServer(id: id)
                }
        }
    }
    
    func sendToServer(id: String) {
        let encoded = id.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? id
        let urls = [
            "https://httpbin.org/get?id=\(encoded)",
            "https://postman-echo.com/get?id=\(encoded)"
        ]

        Task {
            for urlString in urls {
                guard let url = URL(string: urlString) else { continue }
                do {
                    let (_, response) = try await URLSession.shared.data(from: url)
                    if let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) {
                        print("Success: \(id)")
                        return
                    }
                } catch {}
            }
            print("All servers failed")
        }
    }
}

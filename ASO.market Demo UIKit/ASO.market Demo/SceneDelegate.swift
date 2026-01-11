//
//  SceneDelegate.swift
//  ASO.market Demo
//
//  Created by admin on 11.01.2026.
//

import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?


    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        // Use this method to optionally configure and attach the UIWindow `window` to the provided UIWindowScene `scene`.
        // If using a storyboard, the `window` property will automatically be initialized and attached to the scene.
        // This delegate does not imply the connecting scene or session are new (see `application:configurationForConnectingSceneSession` instead).
        guard let _ = (scene as? UIWindowScene) else { return }
    }

    func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {
            guard let url = URLContexts.first?.url else { return }
            handleURL(url)
        }

    func handleURL(_ url: URL) {
        guard let components = URLComponents(url: url, resolvingAgainstBaseURL: true),
              let id = components.queryItems?.first(where: { $0.name == "id" })?.value else { return }
        sendToServer(id: id)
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

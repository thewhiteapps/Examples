---
description: Complete guide for implementing custom URL scheme deep links with fallback support across all major mobile platforms.
---

# Deep Link Integration Guide

{% hint style="info" %}
**URL Format:** `myapp://open?id=GUID`

All implementations include automatic fallback from `httpbin.org` to `postman-echo.com`.
{% endhint %}

## Overview

This guide provides production-ready code examples for handling deep links on:

* **Unity** - Cross-platform game engine
* **React Native** - JavaScript mobile framework
* **Flutter** - Dart-based UI toolkit
* **Android** - Native Kotlin implementation
* **iOS** - Native Swift implementation (UIKit & SwiftUI)

***

## Unity

### Platform Configuration

{% tabs %}
{% tab title="Android" %}
**File:** `Assets/Plugins/Android/AndroidManifest.xml`

```xml
<activity android:name="com.unity3d.player.UnityPlayerActivity" android:exported="true">
    <intent-filter>
        <action android:name="android.intent.action.VIEW" />
        <category android:name="android.intent.category.DEFAULT" />
        <category android:name="android.intent.category.BROWSABLE" />
        <data android:scheme="myapp" />
    </intent-filter>
</activity>
```
{% endtab %}

{% tab title="iOS" %}
Navigate to **Project Settings → Player → iOS → URL Schemes** and add:

```
myapp
```
{% endtab %}
{% endtabs %}

### Handler Script

{% code title="DeepLinkHandler.cs" lineNumbers="true" %}
```csharp
using UnityEngine;
using UnityEngine.Networking;
using System;
using System.Collections;

public class DeepLinkHandler : MonoBehaviour
{
    void OnEnable()
    {
        Application.deepLinkActivated += OnDeepLink;
        if (!string.IsNullOrEmpty(Application.absoluteURL))
            OnDeepLink(Application.absoluteURL);
    }

    void OnDisable() => Application.deepLinkActivated -= OnDeepLink;

    void OnDeepLink(string url)
    {
        var uri = new Uri(url);
        var query = System.Web.HttpUtility.ParseQueryString(uri.Query);
        var id = query["id"];

        if (!string.IsNullOrEmpty(id))
            StartCoroutine(SendRequest(id));
    }

    IEnumerator SendRequest(string id)
    {
        string[] urls = {
            $"https://httpbin.org/get?id={Uri.EscapeDataString(id)}",
            $"https://postman-echo.com/get?id={Uri.EscapeDataString(id)}"
        };

        foreach (var url in urls)
        {
            using var request = UnityWebRequest.Get(url);
            request.timeout = 30;
            yield return request.SendWebRequest();

            if (request.result == UnityWebRequest.Result.Success)
            {
                Debug.Log($"Success: {id}");
                yield break;
            }
        }
        Debug.LogError("All servers failed");
    }
}
```
{% endcode %}

***

## React Native

### Platform Configuration

{% tabs %}
{% tab title="Android" %}
**File:** `android/app/src/main/AndroidManifest.xml`

```xml
<uses-permission android:name="android.permission.INTERNET" />

<activity android:name=".MainActivity" android:launchMode="singleTask" android:exported="true">
    <intent-filter>
        <action android:name="android.intent.action.VIEW" />
        <category android:name="android.intent.category.DEFAULT" />
        <category android:name="android.intent.category.BROWSABLE" />
        <data android:scheme="myapp" />
    </intent-filter>
</activity>
```
{% endtab %}

{% tab title="iOS - Info.plist" %}
**File:** `ios/YourApp/Info.plist`

```xml
<key>CFBundleURLTypes</key>
<array>
    <dict>
        <key>CFBundleURLSchemes</key>
        <array><string>myapp</string></array>
    </dict>
</array>
```
{% endtab %}

{% tab title="iOS - AppDelegate" %}
**File:** `ios/YourApp/AppDelegate.swift`

```swift
import React

func application(
    _ application: UIApplication,
    open url: URL,
    options: [UIApplication.OpenURLOptionsKey : Any] = [:]
) -> Bool {
    return RCTLinkingManager.application(application, open: url, options: options)
}
```
{% endtab %}
{% endtabs %}

### Application Code

{% code title="App.tsx" lineNumbers="true" %}
```tsx
import { useEffect } from 'react';
import { Linking } from 'react-native';

const PRIMARY = 'https://httpbin.org/get';
const BACKUP = 'https://postman-echo.com/get';

async function sendToServer(id: string) {
  for (const base of [PRIMARY, BACKUP]) {
    try {
      const res = await fetch(`${base}?id=${encodeURIComponent(id)}`, { method: 'GET' });
      if (res.ok) return console.log('Success:', id);
    } catch {}
  }
  console.error('All servers failed');
}

function handleUrl(url: string | null) {
  if (!url) return;
  const id = new URL(url.replace('myapp://', 'https://x.com/')).searchParams.get('id');
  if (id) sendToServer(id);
}

export default function App() {
  useEffect(() => {
    Linking.getInitialURL().then(handleUrl);
    const sub = Linking.addEventListener('url', ({ url }) => handleUrl(url));
    return () => sub.remove();
  }, []);

  return <>{/* your app */}</>;
}
```
{% endcode %}

***

## Flutter

### Platform Configuration

{% tabs %}
{% tab title="Android" %}
**File:** `android/app/src/main/AndroidManifest.xml`

```xml
<uses-permission android:name="android.permission.INTERNET" />

<activity android:name=".MainActivity" android:launchMode="singleTask" android:exported="true">
    <intent-filter>
        <action android:name="android.intent.action.VIEW" />
        <category android:name="android.intent.category.DEFAULT" />
        <category android:name="android.intent.category.BROWSABLE" />
        <data android:scheme="myapp" />
    </intent-filter>
</activity>
```
{% endtab %}

{% tab title="iOS" %}
**File:** `ios/Runner/Info.plist`

```xml
<key>CFBundleURLTypes</key>
<array>
    <dict>
        <key>CFBundleURLSchemes</key>
        <array><string>myapp</string></array>
    </dict>
</array>
```
{% endtab %}
{% endtabs %}

### Dependencies

{% code title="pubspec.yaml" %}
```yaml
dependencies:
  app_links: ^6.3.3
  http: ^1.2.2
```
{% endcode %}

### Application Code

{% code title="lib/main.dart" lineNumbers="true" %}
```dart
import 'package:flutter/material.dart';
import 'package:app_links/app_links.dart';
import 'package:http/http.dart' as http;

const primary = 'https://httpbin.org/get';
const backup = 'https://postman-echo.com/get';

Future<void> sendToServer(String id) async {
  for (final base in [primary, backup]) {
    try {
      final res = await http.get(Uri.parse('$base?id=${Uri.encodeComponent(id)}'));
      if (res.statusCode >= 200 && res.statusCode < 300) {
        print('Success: $id');
        return;
      }
    } catch (_) {}
  }
  print('All servers failed');
}

void handleUri(Uri uri) {
  final id = uri.queryParameters['id'];
  if (id != null && id.isNotEmpty) sendToServer(id);
}

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});
  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final _appLinks = AppLinks();

  @override
  void initState() {
    super.initState();
    _appLinks.getInitialLink().then((uri) { if (uri != null) handleUri(uri); });
    _appLinks.uriLinkStream.listen(handleUri);
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    home: Scaffold(body: Center(child: Text('App'))),
  );
}
```
{% endcode %}

***

## Android (Kotlin)

### Manifest Configuration

{% code title="AndroidManifest.xml" %}
```xml
<uses-permission android:name="android.permission.INTERNET" />

<activity android:name=".MainActivity" android:launchMode="singleTask" android:exported="true">
    <intent-filter>
        <action android:name="android.intent.action.VIEW" />
        <category android:name="android.intent.category.DEFAULT" />
        <category android:name="android.intent.category.BROWSABLE" />
        <data android:scheme="myapp" />
    </intent-filter>
</activity>
```
{% endcode %}

### Activity Implementation

{% code title="MainActivity.kt" lineNumbers="true" %}
```kotlin
package com.example.myapp

import android.content.Intent
import android.os.Bundle
import androidx.appcompat.app.AppCompatActivity
import kotlinx.coroutines.*
import java.net.HttpURLConnection
import java.net.URL
import java.net.URLEncoder

class MainActivity : AppCompatActivity() {

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContentView(R.layout.activity_main)
        handleIntent(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        handleIntent(intent)
    }

    private fun handleIntent(intent: Intent?) {
        val id = intent?.data?.getQueryParameter("id") ?: return
        sendToServer(id)
    }

    private fun sendToServer(id: String) {
        val encoded = URLEncoder.encode(id, "UTF-8")
        val urls = listOf(
            "https://httpbin.org/get?id=$encoded",
            "https://postman-echo.com/get?id=$encoded"
        )

        CoroutineScope(Dispatchers.IO).launch {
            for (url in urls) {
                try {
                    val conn = URL(url).openConnection() as HttpURLConnection
                    conn.connectTimeout = 30000
                    conn.readTimeout = 30000
                    if (conn.responseCode in 200..299) {
                        println("Success: $id")
                        return@launch
                    }
                } catch (_: Exception) {}
            }
            println("All servers failed")
        }
    }
}
```
{% endcode %}

***

## iOS (Swift)

### URL Scheme Configuration

{% code title="Info.plist" %}
```xml
<key>CFBundleURLTypes</key>
<array>
    <dict>
        <key>CFBundleURLSchemes</key>
        <array><string>myapp</string></array>
    </dict>
</array>
```
{% endcode %}

### Implementation

{% tabs %}
{% tab title="UIKit" %}
{% code title="SceneDelegate.swift" lineNumbers="true" %}
```swift
import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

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
```
{% endcode %}
{% endtab %}

{% tab title="SwiftUI" %}
{% code title="App.swift" lineNumbers="true" %}
```swift
import SwiftUI

@main
struct MyApp: App {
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

struct ContentView: View {
    var body: some View { Text("App") }
}
```
{% endcode %}
{% endtab %}
{% endtabs %}

***

## Testing

{% tabs %}
{% tab title="Android" %}
```bash
adb shell am start -a android.intent.action.VIEW \
    -d "myapp://open?id=123e4567-e89b-12d3-a456-426614174000"
```
{% endtab %}

{% tab title="iOS Simulator" %}
```bash
xcrun simctl openurl booted "myapp://open?id=123e4567-e89b-12d3-a456-426614174000"
```
{% endtab %}
{% endtabs %}

***

## Quick Reference

| Platform       | Configuration Files                  | Handler Location            |
| -------------- | ------------------------------------ | --------------------------- |
| Unity          | AndroidManifest.xml, Player Settings | DeepLinkHandler.cs          |
| React Native   | AndroidManifest.xml, Info.plist      | App.tsx                     |
| Flutter        | AndroidManifest.xml, Info.plist      | main.dart                   |
| Android        | AndroidManifest.xml                  | MainActivity.kt             |
| iOS            | Info.plist                           | SceneDelegate / App.swift   |

{% hint style="success" %}
**Pro Tip:** Always test deep links on real devices before production deployment. Simulator/emulator behavior may differ slightly from actual devices.
{% endhint %}

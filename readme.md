# Tracking Flow & Interaction Mechanics

To ensure application security and full transparency of statistics, each performer goes through a strictly regulated interaction cycle with the app. The system tracks every stage — from the initial app install in the store to repeated launches over time.

---

## 1. Organic Install (Search & Install)

The first stage is designed to improve the app’s ranking for target keywords in store search results.

**Search**  
The freelancer enters a specified keyword or the full app name directly into the App Store or Google Play search bar.

**Target Action**  
The user installs the app and maintains an active session for several minutes (or longer — up to an hour or more if the app genuinely engages the freelancer).  
This is required so store algorithms register high-quality user interaction rather than a “blank” install.

---

## 2. Ratings & Reviews (Optional)

After successfully exploring the product, the performer helps build a positive public image of the app.

**Rating**  
Submitting a star rating.

**Review Text**  
Writing a detailed review that passes store moderation and increases install conversion for future organic users.

---

## 3. Repeat Opens (Retention)

On Day 2 and subsequent retention days, the system switches to precise tracking.

**Smart Link**  
The freelancer opens a dedicated tracking link.  
At this stage, the system collects metadata for internal analytics (IP address, device, geo).

**Deep Link**  
Once the click is registered in our system, the user is automatically redirected into the app via a deep link using a unique identifier.

**Payload (Data)**  
The identifier contains encrypted information:
- App ID and Freelancer ID  
- Sequential open number (Day 1, Day 2, etc.)

---

## 4. Feedback & Verification (Postback System)

The final stage ensures real-time quality control.

**ID Capture**  
Your app reads the unique identifier when the user enters via the deep link.

**Server-to-Server Postback**  
The app sends a postback request to our server confirming a successful app open.

**Automatic Reconciliation**  
The system matches the received data and automatically credits task completion in the freelancer’s personal dashboard.


# Deep Link Integration Guide

> Handle `myapp://open?id=GUID` deep links with automatic fallback support.

This guide provides complete implementation examples for handling custom URL schemes across all major mobile platforms. Each implementation sends a GET request to `httpbin.org/get?id=GUID` with automatic fallback to `postman-echo.com`.

---

## Table of Contents

- [Unity](#unity)
- [React Native](#react-native)
- [Flutter](#flutter)
- [Android (Kotlin)](#android-kotlin)
- [iOS (Swift)](#ios-swift)
- [Testing](#testing)

---

## Unity

### Android Configuration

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

### iOS Configuration

Navigate to **Project Settings → Player → iOS → URL Schemes** and add: `myapp`

### Deep Link Handler Script

**File:** `DeepLinkHandler.cs`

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

---

## React Native

### Android Configuration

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

### iOS Configuration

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

### Application Code

**File:** `App.tsx`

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

---

## Flutter

### Android Configuration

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

### iOS Configuration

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

### Dependencies

**File:** `pubspec.yaml`

```yaml
dependencies:
  app_links: ^6.3.3
  http: ^1.2.2
```

### Application Code

**File:** `lib/main.dart`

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

---

## Android (Kotlin)

### Manifest Configuration

**File:** `AndroidManifest.xml`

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

### Activity Implementation

**File:** `MainActivity.kt`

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

---

## iOS (Swift)

### URL Scheme Configuration

**File:** `Info.plist`

```xml
<key>CFBundleURLTypes</key>
<array>
    <dict>
        <key>CFBundleURLSchemes</key>
        <array><string>myapp</string></array>
    </dict>
</array>
```

### UIKit Implementation

**File:** `SceneDelegate.swift`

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

### SwiftUI Implementation

**File:** `App.swift`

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

---

## Testing

### Android Emulator / Device

```bash
adb shell am start -a android.intent.action.VIEW \
    -d "myapp://open?id=123e4567-e89b-12d3-a456-426614174000"
```

### iOS Simulator

```bash
xcrun simctl openurl booted "myapp://open?id=123e4567-e89b-12d3-a456-426614174000"
```

---

## Summary

| Platform     | Config Files                        | Handler Location       |
|--------------|-------------------------------------|------------------------|
| Unity        | AndroidManifest.xml, Player Settings| DeepLinkHandler.cs     |
| React Native | AndroidManifest.xml, Info.plist     | App.tsx                |
| Flutter      | AndroidManifest.xml, Info.plist     | main.dart              |
| Android      | AndroidManifest.xml                 | MainActivity.kt        |
| iOS          | Info.plist                          | SceneDelegate / App.swift |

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
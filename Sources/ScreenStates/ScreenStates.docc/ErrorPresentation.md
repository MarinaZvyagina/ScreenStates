# Error Presentation

Everything the default Error placeholders do beyond showing a generic icon and message: telling a connectivity problem or a server failure apart from everything else, an optional second action alongside Retry, and a user-facing message distinct from `localizedDescription`.

## Overview

`.error` is the one state whose presentation can't be fully generic — a timed-out request, a missing article, and a malformed response all deserve different words, and sometimes a different action, even though they're all just an `Error` to ``ScreenStateStore``. This article rounds up the four pieces ``ScreenStateDefaultErrorView``/``ScreenStateDefaultErrorUIView`` use to narrow that gap without you writing a fully custom placeholder.

## The offline-aware variant

``ScreenState/isConnectivityError(_:)`` is `true` for a `URLError` indicating no network connectivity (`.notConnectedToInternet`, `.networkConnectionLost`) or a timed-out request (`.timedOut`). When it's `true`, the default Error placeholders swap their usual warning-triangle icon and "Something Went Wrong" title for a `wifi.exclamationmark` icon and "Connection Issue" instead — the same distinction a fully custom placeholder can make with the same check:

```swift
if ScreenState<Never>.isConnectivityError(error) {
    // show your own offline-specific treatment
}
```

Every other error, including other `URLError` codes, falls back to the generic treatment.

## The server-error variant

``ScreenState/isServerError(_:)`` is `true` for an error conforming to ``ScreenStateServerError`` with a `statusCode` in the 500-599 range — a 5xx-style server failure, distinct from ``isConnectivityError(_:)``'s transport-level check. `URLError` has no HTTP status code of its own (a non-2xx response completes successfully at the `URLSession` level; only your own API layer sees the status code), so adopt the protocol on your own error type to surface it:

```swift
struct APIError: ScreenStateServerError {
    let statusCode: Int
}

store.setError(APIError(statusCode: 503))
```

When it's `true`, the SwiftUI default Error placeholder swaps its icon for `server.rack` and its title for "Service Unavailable" instead of "Something Went Wrong" — the UIKit placeholder has no separate title slot to begin with, so only its icon changes. ``ScreenState/accessibilityAnnouncement`` reflects the same three-way distinction (connectivity/server/generic), so VoiceOver matches what's on screen either way. A fully custom placeholder can make the same distinction with the same check. Every other error, including a `ScreenStateServerError` with a non-5xx status code, falls back to the generic treatment.

## The secondary action slot

Both default Error placeholders take an optional `secondaryAction: (title: String, action: () -> Void)?` alongside `onRetry` — a second button for something other than retrying, like going back to the previous screen instead of hammering a request that's going to fail the same way again:

```swift
ScreenStateDefaultErrorView(error: error, onRetry: reload, secondaryAction: (title: "Go Back", action: goBack))
ScreenStateDefaultErrorUIView(error: error, onRetry: reload, secondaryAction: (title: "Go Back", action: goBack))
```

It's `nil` by default, so every existing call site keeps showing just Retry (or nothing, if `onRetry` is also `nil`) until you opt in.

## A user-facing message, distinct from localizedDescription

`error.localizedDescription` is often a debugging string, or — for a plain `Error` with no `CustomStringConvertible`/`LocalizedError` conformance — just the type name, not something to put in front of the person using the app. Conform your own error type to ``ScreenStateDisplayableError`` to supply a message meant to actually be read:

```swift
struct APIError: ScreenStateDisplayableError {
    let displayMessage: String
}

store.setError(APIError(displayMessage: "That article was removed."))
```

``ScreenState/displayMessage(for:)`` checks for that conformance and falls back to `localizedDescription` for every other error. The default Error placeholders call it instead of `error.localizedDescription` directly, so adopting ``ScreenStateDisplayableError`` is enough to change what they show — no call-site changes needed.

`displayMessage` is a computed property, not a value captured once at `init` time — so, unlike the package's own built-in placeholder strings (see <doc:Localization>'s "Dynamic Type across languages" section for why those resolve once, eagerly, and don't respond to a later locale change), your own `displayMessage` is free to resolve fresh from `String(localized:)` on every access:

```swift
struct APIError: ScreenStateDisplayableError {
    enum Reason {
        case articleRemoved
        case rateLimited
    }

    let reason: Reason

    var displayMessage: String {
        switch reason {
        case .articleRemoved:
            String(localized: "That article was removed.", comment: "Shown when a fetched article no longer exists")
        case .rateLimited:
            String(localized: "Too many requests. Try again in a moment.", comment: "Shown when the API rate-limits the request")
        }
    }
}
```

Put these strings in your app's own String Catalog like any other user-facing text — `ScreenStateDisplayableError` doesn't impose any localization mechanism of its own, it just gives the default Error placeholders a hook to call into whatever yours already is.

## See Also

- ``ScreenState``
- ``ScreenStateDisplayableError``
- ``ScreenStateServerError``
- ``ScreenStateDefaultErrorView``
- ``ScreenStateDefaultErrorUIView``
- <doc:Accessibility>

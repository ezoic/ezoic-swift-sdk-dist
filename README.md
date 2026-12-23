# Ezoic Ads SDK for iOS

The official Swift Package Manager distribution for the Ezoic Ads SDK.
This repository contains the SwiftPM manifest and the pre-built
XCFramework binary releases (`EzoicConsentCore`, `EzoicCmpSDK` and
`EzoicAdsSDK`) — the source code lives in a private Ezoic repository.

For Android / Kotlin, the equivalent distribution lives on Maven
Central as `com.ezoic.sdk:ezoic-ads-sdk`.

## Requirements

- iOS 15.0 or later (Xcode 27 enforces a 15.0 floor; the SDK is built with Xcode 26.6 and verified against Xcode 27)
- Xcode 26.2 or later (the framework is built with Xcode 26.6 and
  `BUILD_LIBRARY_FOR_DISTRIBUTION=YES`, so it is module-stable across
  consumer Swift versions from 6.2 on; Xcode 27 is verified in CI)
- Swift 5.9 or later
- Google Mobile Ads 13.3 or later, below 14 (resolved by Swift Package
  Manager; an app that pins an older 13.x must move to 13.3 or later)

## Installation

### Swift Package Manager (Xcode)

1. In Xcode: **File → Add Package Dependencies…**
2. Enter the URL:
   ```
   https://github.com/ezoic/ezoic-swift-sdk-dist.git
   ```
3. Pick the version. For pre-releases use **Exact Version**; for
   stable releases use **Up to Next Major Version**.
4. Add **one** library to your app target:

| Product | What it is |
|---|---|
| `EzoicAdsSDK` | The ads SDK with the built-in CMP and Meta Audience Network. Most apps want this one. |
| `EzoicAdsSDKWithoutCMP` | The ads SDK without the built-in CMP, for apps that use another CMP (also set `cmpEnabled = false`). Same `import EzoicAdsSDK`; none of the CMP's code is linked. See [Using your own CMP](#using-your-own-cmp). |
| `EzoicAdsSDKNoMeta`, `EzoicAdsSDKWithoutCMPNoMeta` | The same two without Meta Audience Network. See [Leaving Meta out](#leaving-meta-out). |
| `EzoicCmpSDK` | The built-in CMP alone, for Ezoic publishers whose app doesn't use Ezoic ads. |

Each comes with `EzoicConsentCore`, a small module with the consent types
(`ConsentOutcome`, `ConsentDecisionType`, `EzoicErrorCode`) that
`import EzoicAdsSDK` and `import EzoicCmpSDK` re-export; you don't add it
yourself.

Every ads product includes InMobi; see [InMobi](#inmobi).

Xcode resolves five transitive packages alongside `EzoicAdsSDK`:

- `prebid-mobile-ios-sdk` (https://github.com/prebid/prebid-mobile-ios-sdk,
  pinned to the exact version the binary was built against; currently
  3.4.1) for header bidding. If your app also depends on Prebid directly,
  use this URL and the same version.
- `swift-package-manager-google-mobile-ads` (13.3 or later, below 14) for
  GAM
- `swift-package-manager-amazon-aps`
  (https://github.com/amzn/swift-package-manager-amazon-aps, exactly
  5.6.6) for Amazon APS. If your app also adds Amazon's package, use the
  same version.
- `googleads-mobile-ios-mediation-meta`
  (https://github.com/googleads/googleads-mobile-ios-mediation-meta,
  exactly tag 6.21.100: adapter 6.21.1.0 with Meta Audience Network SDK
  6.21.1), so Meta Audience Network bids through GAM SDK Bidding. Both
  libraries are static, so nothing extra is embedded in your app. The
  `EzoicAdsSDK` and `EzoicAdsSDKWithoutCMP` products link the adapter
  themselves, so no `-ObjC` is needed. If your app also adds Google's Meta
  adapter or `FBAudienceNetwork`, use the same versions.
- `googleads-mobile-ios-mediation-inmobi`
  (https://github.com/googleads/googleads-mobile-ios-mediation-inmobi,
  exactly tag 11.5.000: adapter 11.5.0.0 with InMobi SDK 11.5.0), so InMobi
  bids through GAM SDK Bidding. See [InMobi](#inmobi).

### InMobi

InMobi bids for your banner, interstitial and rewarded inventory through
Google Ad Manager SDK Bidding, with Google's InMobi mediation adapter.
Those impressions report as Google Ad Manager. Your app needs no InMobi
account, placement IDs or code: Ezoic sets the placements up in Google Ad
Manager.

- **In every ads product.** `EzoicAdsSDK`, `EzoicAdsSDKWithoutCMP`,
  `EzoicAdsSDKNoMeta` and `EzoicAdsSDKWithoutCMPNoMeta` all include it and
  link the adapter themselves, so no `-ObjC` is needed.
- **Google Mobile Ads 13.3 or later.** The adapter requires it.
- **`InMobiSDK.framework` is a dynamic framework.** Xcode embeds it when
  your app target links the package. If only a framework target links it
  (Unity's `UnityFramework`, for example), also add `InMobiSDK` to the app
  target so it is embedded; otherwise the app stops at launch with
  `Library not loaded: @rpath/InMobiSDK.framework`. If your app also adds
  Google's InMobi adapter or `InMobiSDK`, use the same versions.
- **SKAdNetwork.** Add InMobi's `wzmmz9fp6w.skadnetwork` to
  `SKAdNetworkItems`; see [Info.plist](#infoplist).
- **Privacy.** Google's adapter passes the SDK's COPPA setting to InMobi as
  age-restricted, and InMobi reads the `IABTCF_*` / `IABGPP_*` consent
  strings the built-in CMP or your CMP stores. `InMobiSDK.framework` ships
  its own privacy manifest; include InMobi in your App Store privacy
  answers.
- **CocoaPods** is frozen (below) and does not include InMobi.

### Leaving Meta out

Meta does not allow its SDK in apps whose primary audience is children
under 13, or ad requests for users an age gate identifies as under 13.
Such apps add `EzoicAdsSDKNoMeta` (or `EzoicAdsSDKWithoutCMPNoMeta`)
instead of `EzoicAdsSDK`. Same `import EzoicAdsSDK`; the app still
builds, no Meta code is linked, and Meta no longer bids. With CocoaPods,
use `pod 'EzoicAdsSDK/Core'` instead of `pod 'EzoicAdsSDK'`.

### Swift Package Manager (Package.swift)

```swift
dependencies: [
    .package(
        url: "https://github.com/ezoic/ezoic-swift-sdk-dist.git",
        exact: "1.35.1"
    )
],
targets: [
    .target(
        name: "MyApp",
        dependencies: [
            .product(name: "EzoicAdsSDK", package: "ezoic-swift-sdk-dist")
            // or, with your own CMP:
            // .product(name: "EzoicAdsSDKWithoutCMP", package: "ezoic-swift-sdk-dist")
        ]
    )
]
```

### Using your own CMP

If your app runs another CMP (Google UMP, OneTrust, Didomi, …), add the
`EzoicAdsSDKWithoutCMP` product instead of `EzoicAdsSDK` and set
`cmpEnabled = false`:

```swift
let configuration = EzoicConfiguration(domain: "example.com", cmpEnabled: false)
```

The SDK reads your CMP's `IABTCF_*` / `IABGPP_*` keys as before and
behaves exactly as with `cmpEnabled = false`; none of the built-in CMP's
code is in your app. `EzoicAds.isBuiltInCmpIncluded` is `false` in such an
app. Available from 1.24.0.

Don't combine `EzoicAdsSDKWithoutCMP` with the `EzoicCmpSDK` product: an app
that uses Ezoic ads and the built-in CMP adds `EzoicAdsSDK`, which includes it.

### CocoaPods (frozen)

CocoaPods trunk becomes read-only on December 2, 2026. Versions already
on trunk keep installing, but no new versions are published there after
the last one pushed before December 1, 2026. Use Swift Package Manager
to keep getting updates.

```ruby
pod 'EzoicAdsSDK', '~> 1.0'
```

Then `pod install`. The pod vends a CocoaPods build of the same sources
and brings in `PrebidMobile`, `Google-Mobile-Ads-SDK`,
`AmazonPublisherServicesSDK` and (in the default `Meta` subspec)
`GoogleMobileAdsMediationFacebook` transitively. In Swift, import the binary
module:

```swift
import EzoicAdsSDKBinary
```

## Quick start

```swift
import EzoicAdsSDK

@main
struct MyApp: App {
    init() {
        let configuration = EzoicConfiguration(
            domain: "example.com",
            debugEnabled: true
        )

        EzoicAds.shared.initialize(configuration: configuration) { result in
            switch result {
            case .success:
                print("Ezoic Ads SDK initialized")
            case .failure(let error):
                print("Ezoic Ads SDK init failed: \(error)")
            }
        }
    }

    var body: some Scene { /* … */ }
}
```

To render a banner, attach an `EzoicBannerView` to a view controller
and call `loadAd(adUnitIdentifier:)` with the integer placement ID
provided to you by Ezoic:

```swift
let banner = EzoicBannerView()
banner.loadAd(adUnitIdentifier: 101)
view.addSubview(banner)
```

## Info.plist

You must add your Google Mobile Ads App ID to your app's `Info.plist`,
the same way you do for any GMA integration:

```xml
<key>GADApplicationIdentifier</key>
<string>ca-app-pub-XXXXXXXXXXXXXXXX~YYYYYYYYYY</string>
```

For App Tracking Transparency (recommended) also add:

```xml
<key>NSUserTrackingUsageDescription</key>
<string>This identifier will be used to deliver personalized ads to you.</string>
```

Add the SKAdNetwork IDs of the demand the SDK uses to `SKAdNetworkItems`,
including InMobi's `wzmmz9fp6w.skadnetwork` and Meta Audience Network's
`v9wttpbfk9.skadnetwork` and `n38lu8286q.skadnetwork`. The full list is at
[docs.ezoic.com/skadnetworkids.xml](https://docs.ezoic.com/skadnetworkids.xml).

## Versioning

Versions in this repo mirror the underlying SDK version (e.g.,
`1.0.0-rc6`). Stable releases (`1.0.0`, `1.1.0`, …) follow
[semantic versioning](https://semver.org). Pre-release tags
(`1.0.0-rc1`, `1.0.0-rc2`, …) carry the same parity contract as the
Kotlin SDK release candidates on Maven Central.

## Support

Contact your Ezoic account representative for integration support.

## License

Proprietary — see https://www.ezoic.com/terms.

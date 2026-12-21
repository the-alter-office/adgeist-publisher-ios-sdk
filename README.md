[![Swift Package](https://img.shields.io/github/v/release/the-alter-office/adgeist-publisher-ios-sdk?label=Swift%20Package)](https://github.com/the-alter-office/adgeist-publisher-ios-sdk/releases)

---

# Adgeist Mobile Ads SDK for iOS

AdgeistKit is a binary Swift package with no dependencies of its own. It works with SwiftUI and UIKit, and needs Xcode 16 and iOS 15.6 or later.

Before ads will serve you need an Adgeist publisher account with your bundle ID whitelisted.

## Install

In Xcode, **File → Add Package Dependencies**, paste the URL, pick **Up to Next Major Version** from the latest release, and add **AdgeistKit** to your app target.

```
https://github.com/the-alter-office/adgeist-publisher-ios-sdk
```

Or in `Package.swift`:

```swift
.package(
    url: "https://github.com/the-alter-office/adgeist-publisher-ios-sdk.git",
    from: "1.0.25"
)
```

```swift
.product(name: "AdgeistKit", package: "adgeist-publisher-ios-sdk")
```

## Configure

Your publisher ID goes in `Info.plist` under `ADGEIST_APP_ID`. You'll find it in the Adgeist web interface.

```xml
<!-- Sample Adgeist app ID: 69326f9fbb280f9241cabc94 -->
<key>ADGEIST_APP_ID</key>
<string>YOUR_ADGEIST_ID</string>
```

Every ad request is attributed to that ID and carries your bundle identifier as its `Origin`. Both have to match what's registered in the dashboard. If either doesn't, the request is rejected and you get an `AW6` warning back.

No `ADGEIST_APP_ID` yet? You can still build against the SDK. [Preview](#preview) renders real ad layouts locally without an ID, an ad space or a network call, so the integration work doesn't have to wait on the dashboard.

## Initialize

Call `AdgeistCore.shared.initialize()` at launch, as early in the lifecycle as you can. It warms the web view, the network connection and the render assets so your first ad paints faster.

```swift
@main
struct MyApp: App {

    init() {
        AdgeistCore.shared.initialize()
    }

    var body: some Scene {
        WindowGroup {
            RootView()
        }
    }
}
```

From an app delegate:

```swift
func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
) -> Bool {
    AdgeistCore.shared.initialize()
    return true
}
```

## Show an ad

In SwiftUI, `AdBanner` loads itself when it appears. Only `adId` is required:

```swift
import SwiftUI
import AdgeistKit

struct FeedView: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                Text("Sponsored")

                AdBanner(
                    adId: "YOUR_AD_SPACE_ID",
                    width: 320,                      // CGFloat? = nil
                    height: 300,                     // CGFloat? = nil
                    reserveSpace: true,              // Bool = false
                    onEvent: { event in print(event.code) }
                )
            }
            .padding()
        }
    }
}
```

In UIKit, you set `onEvent` as a property and call `load()` yourself:

```swift
import UIKit
import AdgeistKit

final class FeedViewController: UIViewController {

    private let adView = AdView(
        adId: "YOUR_AD_SPACE_ID",
        width: 320,                                 // CGFloat? = nil
        height: 300,                                // CGFloat? = nil
        reserveSpace: true                          // Bool = false
    )

    override func viewDidLoad() {
        super.viewDidLoad()

        adView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(adView)

        NSLayoutConstraint.activate([
            adView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            adView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor)
        ])

        adView.onEvent = { event in print(event.code) }

        adView.load()
    }
}
```

`AdView` is `@MainActor` and has no `init(coder:)`, so build it in code and keep it off your storyboards.

That's the whole surface for display ads, apart from these:

```swift
AdgeistCore.shared.initialize()
await AdgeistCore.shared.requestAdTrackingAutorisation()    // -> Bool
AdgeistCore.shared.setUserDetails(userId:userName:email:phone:)   // all optional

struct AdgeistEvent {
    let code: String            // "AE1" and friends
    let type: AdgeistEventType  // .adLoaded | .adClicked | .adNoFill | .adNetworkError | .adWarning
    let message: String
    let data: [String: String]?
}
```

Everything except the ID has a default, so pass only what you need. Swift wants the arguments in the order above — you can skip any of them, but you can't reorder the ones you keep.

### Custom styling

You can make display and companion ads match the look of your app: colours, corners, border, fonts and the call-to-action button. Pass `styleOptions` to `AdBanner` or `AdView`, and pass `fontUrl` if you want to load your own font. Both go after `reserveSpace` in the argument list.

```swift
let brandStyle = AdStyleOptions(
    backgroundColor: "#141A17",
    cornerRadius: "MD",
    showBorder: false,
    adLabel: "SPONSORED",
    titleColor: "#F5F7F6",
    titleFontStyle: "BOLD",
    ctaStyle: "OUTLINE",
    ctaShape: "ROUNDED"
)

AdBanner(
    adId: "YOUR_AD_SPACE_ID",
    width: 300,
    height: 250,
    styleOptions: brandStyle,
    fontUrl: "https://fonts.googleapis.com/css2?family=Inter:wght@400;700&display=swap"
)
```

To check the look before your ad space is live, pass the same style and font to a [preview](#preview):

```swift
AdBannerPreview(
    type: .display,
    width: 300,
    height: 250,
    styleOptions: brandStyle,
    fontUrl: "https://fonts.googleapis.com/css2?family=Inter:wght@400;700&display=swap"
)
```

Good to know:

- Styling works on display and companion ads. Banner ads aren't styled.
- Anything you set here overrides the styling set for the ad space on adgeist.ai. Anything you leave out keeps that setting, or the default in the table below if there isn't one.
- Values are case-sensitive (`"MD"`, not `"md"`), and colours are hex: `#RGB` or `#RRGGBB`. If a value isn't valid, that field is skipped and the default is used.
- `theme: "DARK"` gives the card a dark look in one go: a `#121417` background, `#2C3036` border, `#F2F4F6` headline and brand name, `#A0A8B1` body text and a `#23845F` button with `#FFFFFF` text. `LIGHT` keeps the defaults. Any colour you set yourself, or for the ad space on adgeist.ai, still wins over the theme.
- `fontUrl` must be a public `https` link to either a stylesheet, such as a Google Fonts URL, or a font file (`.woff2`, `.woff`, `.ttf`, `.otf`). When you set it, it replaces `fontFamily`. If the font is hosted on another domain, that server has to allow cross-origin requests (`Access-Control-Allow-Origin`), otherwise the card uses the system font.

| Field | What it changes | Values | Default |
| --- | --- | --- | --- |
| `backgroundColor` | Card background | Hex colour | `#FFFFFF` |
| `cornerRadius` | How rounded the card's corners are | `SM` (4px), `MD` (8px), `LG` (12px), `XL` (16px) | Square corners |
| `showBorder` | Whether the card has a border | `true`, `false` | `true` |
| `borderColor` | Border colour | Hex colour | `#E0E0E0` |
| `adLabel` | The label that marks the card as an ad | `AD`, `ADVERTISEMENT`, `SPONSORED`, `PROMOTED`, `PARTNER_CONTENT` | `AD` (shown as "Ad") |
| `fontFamily` | Font for all text on the card. `custom` uses the font from `fontUrl` | `system-ui`, `Roboto`, `Open Sans`, `Lato`, `Montserrat`, `Inter`, `Poppins`, `custom` | System font |
| `titleColor` | Headline colour | Hex colour | `#111418` |
| `titleFontStyle` | Headline style | `NORMAL`, `BOLD`, `ITALIC` | `BOLD` |
| `descriptionColor` | Body text colour | Hex colour | `#58616B` |
| `descriptionFontStyle` | Body text style | `NORMAL`, `BOLD`, `ITALIC` | `NORMAL` |
| `brandNameColor` | Brand name colour. Display ads only | Hex colour | `#111418` (`#58616B` on short, wide sizes where it sits above the headline) |
| `brandNameFontStyle` | Brand name style. Display ads only | `NORMAL`, `BOLD`, `ITALIC` | Semi-bold |
| `ctaStyle` | How the button is drawn: filled, outlined, or as a plain link | `FILLED`, `OUTLINE`, `LINK` | `FILLED` |
| `ctaShape` | Shape of the button's corners | `SQUARE`, `ROUNDED`, `PILL` | `PILL` |
| `ctaBackgroundColor` | Button fill colour. Only used when `ctaStyle` is `FILLED` | Hex colour | `#1E6B52` |
| `ctaTextColor` | Button text colour | Hex colour | `#FFFFFF` |
| `ctaBorderColor` | Button border colour | Hex colour | No border |
| `theme` | Preset colours for the card, text and button. Any colour field you set overrides the theme's value for that field | `LIGHT`, `DARK` | `LIGHT` |

## Instream video ads

Instream ads play inside your own video player. At the break times you choose, AdgeistKit pauses your video, plays an Adgeist video ad over your player, and then resumes your video where it stopped.

You need AdgeistKit 1.1.0 or later and a **video** ad space from [adgeist.ai](https://adgeist.ai).

### 1. Connect your player

Conform to `AdgeistPlayerAdapter` so AdgeistKit can read your player's position and pause and resume it. For `AVPlayer`:

```swift
import AVFoundation
import AdgeistKit

@MainActor
final class AVPlayerAdapter: AdgeistPlayerAdapter {

    private let player: AVPlayer

    init(player: AVPlayer) {
        self.player = player
    }

    var currentTime: TimeInterval {
        player.currentTime().seconds
    }

    var duration: TimeInterval? {
        guard let seconds = player.currentItem?.duration.seconds, seconds.isFinite else { return nil }
        return seconds
    }

    var isPlaying: Bool {
        player.rate != 0
    }

    var isMuted: Bool {
        player.isMuted || player.volume == 0
    }

    func pause() {
        player.pause()
    }

    func play() {
        player.play()
    }
}
```

Return `nil` from `duration` while the video's length isn't known yet, and for live streams.

### 2. Choose the break times

| Break time      | When the ad plays                 |
| --------------- | --------------------------------- |
| `.seconds(0)`   | Pre-roll, before the video starts |
| `.seconds(30)`  | 30 seconds into the video         |
| `.percent(50)`  | Halfway through the video         |
| `.percent(100)` | Post-roll, when the video ends    |

Each break plays once. Breaks the viewer seeks past are skipped. Percent breaks don't play on live streams (`VideoInfo(live: true)`) or while the video's length is unknown.

### 3. Start ads for the video

Call `attach` right after you give your player the video, and keep the session for as long as the video is on screen:

```swift
player.replaceCurrentItem(with: AVPlayerItem(url: videoURL))
player.play()

session = AdgeistInstream.attach(
    host: playerContainer,
    adspaceId: "YOUR_VIDEO_AD_SPACE_ID",
    player: AVPlayerAdapter(player: player),
    breaks: [.seconds(0), .percent(50), .percent(100)],
    videoInfo: VideoInfo(live: false),
    infoHost: adInfoContainer
)
```

`host` is a plain `UIView` that contains your video, such as the view your `AVPlayerLayer` draws into or the view you put `AVPlayerViewController.view` in. The ad covers exactly that view and follows its size. Add your player to it before you call `attach`, and don't pass `AVPlayerViewController.view` or its `contentOverlayView` directly. `videoInfo` and `infoHost` are optional. See [Ad info bar](#ad-info-bar-optional) for `infoHost`.

Start a new session for every video.

| Call                        | What it does                                                                                                       |
| --------------------------- | ------------------------------------------------------------------------------------------------------------------ |
| `session.setHost(view)`     | Moves ads to another player view. Pass `nil` when the view goes away                                               |
| `session.setInfoHost(view)` | Moves the ad info bar to another container. Pass `nil` when the container goes away                                |
| `session.showBreakNow()`    | Plays an ad right away, in addition to your scheduled breaks                                                       |
| `session.detach()`          | Stops ads for this video and removes any ad on screen. Call it when the viewer closes the player or switches video |

Good to know:

- The ad has its own controls: mute, a countdown, and **See advertiser**, which opens the advertiser's page. Tapping the ad pauses and resumes it. Ads can't be skipped.
- The ad starts with sound unless your player is muted. AdgeistKit doesn't change your app's audio session. Use the `.playback` category, as video apps normally do, or the ad is silent while the silent switch is on.
- If an ad isn't ready within 3 seconds, your video resumes without one.
- `AVPlayerViewController`'s own full-screen mode shows the video outside `host`, where the ad can't cover it. For full screen, resize `host` instead; the ad follows it.
- Instream ads don't call `onEvent`. Impressions and clicks are reported for you.

### Ad info bar (optional)

During an ad, AdgeistKit can show a bar below your player with the advertiser's logo, brand name, ad title and an **OPEN** button.

Put an empty view directly below your player in a vertical `UIStackView`, and pass it as `infoHost`:

```swift
let adInfoContainer = UIView()

let stack = UIStackView(arrangedSubviews: [playerContainer, adInfoContainer])
stack.axis = .vertical
```

- Keep the container empty and don't give it a height.
- You don't need to show or hide it. The bar shows only while an ad plays in portrait and your player isn't full screen. The rest of the time AdgeistKit hides the container, so the stack view gives it no space.

### SwiftUI

SwiftUI's `VideoPlayer` doesn't expose its view, so show your video through a `UIViewRepresentable`. Keep the player and the session in an `ObservableObject`, so SwiftUI updates don't restart the pre-roll:

```swift
@MainActor
final class PlayerModel: ObservableObject {

    let player = AVPlayer()
    private var session: InstreamSession?
    private weak var host: UIView?

    func load(_ url: URL) {
        session?.detach()
        player.replaceCurrentItem(with: AVPlayerItem(url: url))
        player.play()
        session = AdgeistInstream.attach(
            host: host,
            adspaceId: "YOUR_VIDEO_AD_SPACE_ID",
            player: AVPlayerAdapter(player: player),
            breaks: [.seconds(0), .percent(50), .percent(100)]
        )
    }

    func close() {
        session?.detach()
        session = nil
    }

    func bind(_ view: UIView) {
        host = view
        session?.setHost(view)
    }

    func unbind(_ view: UIView) {
        guard host === view else { return }
        host = nil
        session?.setHost(nil)
    }
}

final class PlayerUIView: UIView {
    override class var layerClass: AnyClass { AVPlayerLayer.self }
}

struct PlayerSurface: UIViewRepresentable {

    let model: PlayerModel

    func makeCoordinator() -> PlayerModel {
        model
    }

    func makeUIView(context: Context) -> PlayerUIView {
        let view = PlayerUIView()
        (view.layer as? AVPlayerLayer)?.player = model.player
        model.bind(view)
        return view
    }

    func updateUIView(_ uiView: PlayerUIView, context: Context) {}

    static func dismantleUIView(_ uiView: PlayerUIView, coordinator: PlayerModel) {
        coordinator.unbind(uiView)
    }
}
```

```swift
struct WatchView: View {

    @StateObject private var model = PlayerModel()
    let url: URL

    var body: some View {
        PlayerSurface(model: model)
            .aspectRatio(16 / 9, contentMode: .fit)
            .onAppear { model.load(url) }
            .onDisappear { model.close() }
    }
}
```

## Preview

Sometimes you want the layout settled before the ad space exists, or you want to check a format still renders after upgrading the SDK. `AdBannerPreview` and `AdViewPreview` render a sample creative through the same renderer the real ads use.

No ad request goes out, no ad space ID is involved, and `ADGEIST_APP_ID` doesn't need to be set. Nothing is reported either — no impressions, no clicks, no telemetry — so your live numbers stay clean.

```swift
AdBannerPreview(
    type: .display,        // .banner | .display | .companion
    media: .video,         // .image | .gif | .video
    isResponsive: true,    // true fills and crops, false letterboxes
    width: 300,
    height: 250
)
```

The UIKit version takes the same arguments and, like `AdView`, waits for `load()`. `onEvent` behaves as it does on the live components — an argument on `AdBannerPreview`, a property on `AdViewPreview`:

```swift
private let preview = AdViewPreview(
    type: .display,        // .banner | .display | .companion
    media: .video,         // .image | .gif | .video
    isResponsive: true,    // true fills and crops, false letterboxes
    width: 300,
    height: 250
)

override func viewDidLoad() {
    super.viewDidLoad()

    preview.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(preview)

    NSLayoutConstraint.activate([
        preview.centerXAnchor.constraint(equalTo: view.centerXAnchor),
        preview.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor)
    ])

    preview.load()
}
```

Leave `creativeUrl` out and you get a bundled sample matched to your slot's aspect ratio. Point it at your own artwork when you have some:

```swift
AdBannerPreview(
    type: .companion,
    creativeUrl: "https://example.com/creative.mp4",   // 16:9 video for .companion
    companionUrl: "https://example.com/banner.png",    // 16:3 image, .companion only
    title: "Your headline",
    description: "Your body copy",
    ctaUrl: "https://example.com",
    width: 300,
    height: 250
)
```

Media type comes from the file extension, so an `.mp4` plays as video without you saying so. `ctaUrl` and `deepLinkUrl` behave exactly as they do on a live ad: the deep link is tried first and the CTA is the fallback. Empty `title` and `description` fall back to placeholder copy written at the real character limits, which is the quickest way to see where your own text will overflow — banners render neither, so don't expect them there. `reserveSpace` exists only so the argument lists match the live components; it does nothing here.

When the ad space is ready, delete the preview-only arguments, change the type and pass the ID. Everything about sizing and events stays put.

```swift
AdBannerPreview(type: .display, media: .video, width: 300, height: 250)
AdBanner(adId: "YOUR_AD_SPACE_ID",              width: 300, height: 250)
```

```swift
let preview = AdViewPreview(type: .display, media: .video, width: 300, height: 250)
let adView  = AdView(adId: "YOUR_AD_SPACE_ID",             width: 300, height: 250)
```

## Sizing

Pass the size of the slot you're filling. Leave an axis out and it fills its parent, so `height: 300` inside a `VStack` gives you a full-width ad 300 tall, and `width: 300` does the mirror image inside an `HStack`.

Server dimensions beat anything you pass. Treat `width` and `height` as a fallback for responses that don't carry their own, not as a demand.

By default the view has zero size until the ad resolves and then grows into place, which pushes whatever sits below it down the screen. When that matters, claim the space up front:

```swift
AdBanner(
    adId: "YOUR_AD_SPACE_ID",
    width: 320,
    height: 300,
    reserveSpace: true
)
```

If a non-responsive ad comes back with no dimensions and you passed none either, the ad fills its parent and you get an `AW3` warning. That's the SDK asking you for a size.

On the UIKit side, `AdView` reports its own intrinsic content size for fixed-size ads, so constrain where it sits rather than how big it is. For responsive ads, constrain the axes you didn't pass.

## Events

`onEvent` is optional and always called on the main thread.

```swift
AdBanner(adId: "YOUR_AD_SPACE_ID", onEvent: { event in
    switch event.type {
    case .adLoaded: break
    case .adClicked: break
    case .adNoFill: break
    case .adNetworkError: break
    case .adInternalError: break
    case .adWarning: break
    }
})
```

In UIKit it's a property, and it needs to be set before `load()` runs:

```swift
adView.onEvent = { event in
    print(event.code, event.type.rawValue, event.message)
}

adView.load()
```

Each event carries a `code` (`AE1` and friends), a `type` (`AdgeistEventType`), a human-readable `message`, and sometimes `data`, which holds `reason` on load failures. Branch on `code` or `type`. The message text can be localized and isn't stable, so it's for your logs, not your logic.

## When ads don't show up

Attach `onEvent`, print the code, and check it against this list. It's almost always one of them.

**`AE1`** — no campaign is running for that ad space. Your integration is fine; hide the placement when you see it.

**`AW6`** — request rejected. `ADGEIST_APP_ID` missing or wrong, bundle ID not whitelisted, or an ad space ID that doesn't exist.

**`AE2`** — the request didn't complete. Device offline, timed out, or a server error.

**`AE3`** — the creative didn't render. Send us the code and `data.reason`.

**`AE4`** — the ad response couldn't be parsed by this SDK version. Retry later; if it keeps happening, send us the code.

**`AL1`, but still a blank space** — the ad loaded into a slot with no height. See [Sizing](#sizing).

**No events at all** — `load()` never ran, or the view never made it into the window. UIKit needs the explicit call; SwiftUI handles it on appear.

When you can't tell whether it's your layout or the delivery, render the same placement with a [preview](#preview). If the preview looks right, the layout is sound and the problem is on the request side.

## User details

Optional. Attach user details for targeted ads.

```swift
AdgeistCore.shared.setUserDetails(
    userId: "12345",
    userName: "Jane Doe",
    email: "jane@example.com",
    phone: "+91833838383"
)
```

Every argument is optional, so pass only what you have. Phone numbers need the country code — `"+91833838383"`, not `"833838383"`.

Call it when the user signs in, and again whenever one of the details changes. What you pass is remembered between launches, so once per sign-in is enough.

## Tracking authorisation

Optional. Tracking authorisation improves targeting, and ads serve without it.

```swift
let authorised = await AdgeistCore.shared.requestAdTrackingAutorisation()
```

You get `true` when tracking is authorised. The system prompt only shows while the app is active and authorisation is still undetermined, and the status is resolved once per launch — so call it before your first ad loads or it won't count until next time. If your app already calls `ATTrackingManager.requestTrackingAuthorization` itself, don't call this; the SDK picks up whatever status you've set.

Either way you need `NSUserTrackingUsageDescription` in `Info.plist`. iOS kills apps that touch AppTrackingTransparency without it.

```xml
<key>NSUserTrackingUsageDescription</key>
<string>YOUR_REASON</string>
```

## Event reference

Prefixes: `AL` lifecycle, `AI` interaction, `AE` error, `AW` warning.

| Code | type               | Meaning                | When it occurs                  | Possible cause                                                   | Recommended action                            |
| ---- | ------------------ | ---------------------- | ------------------------------- | ---------------------------------------------------------------- | --------------------------------------------- |
| AL1  | `AD_LOADED`        | Ad loaded successfully | Creative rendered               | —                                                                | —                                             |
| AI1  | `AD_CLICKED`       | Ad clicked             | User taps the ad                | —                                                                | —                                             |
| AI2  | `AD_IMPRESSION`    | Ad impression recorded | Ad viewed and impression sent   | —                                                                | —                                             |
| AE1  | `AD_NO_FILL`       | No ad available        | Server returns no ad            | No active campaign for the ad space                              | Hide the placement                            |
| AE2  | `AD_NETWORK_ERROR` | Ad request failed      | Ad request does not complete    | Device offline, timeout, or server error                         | Retry later                                   |
| AE3  | `AD_INTERNAL_ERROR` | Ad failed to render   | While rendering the creative    | Web view error                                                   | Contact support with `code` and `data.reason` |
| AE4  | `AD_INTERNAL_ERROR` | Ad response could not be parsed | After the ad response  | Response format not supported by this SDK version                | Retry later; if it keeps happening, contact support with `code` |
| AW3  | `AD_WARNING`       | Ad has no size         | After the ad response           | Server returned no dimensions and no `width`/`height` was passed | Pass `width` and `height`                     |
| AW6  | `AD_WARNING`       | Ad request rejected    | Before or during the ad request | Missing `ADGEIST_APP_ID`, or request rejected (HTTP 4xx)         | Check `Info.plist` and the ad space ID        |

A load cancelled by a newer `load()` call emits nothing.

---

## Support

If you run into any difficulties while integrating or using the Adgeist Mobile Ads SDK, reach out to contact@thealteroffice.com and we'll help you get it sorted out.

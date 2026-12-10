import SwiftUI
import UIKit

enum AppLinks {
    static let writeReview = URL(string: "https://apps.apple.com/app/id6836742081?action=write-review")!
    static let privacy = URL(string: "https://ecomswiftllc.github.io/shrinkly/privacy/")!
    static let terms = URL(string: "https://ecomswiftllc.github.io/shrinkly/terms/")!
    static let support = URL(string: "https://ecomswiftllc.github.io/shrinkly/support/")!
    static let licences = URL(string: "https://ecomswiftllc.github.io/shrinkly/licenses/")!
    static let ffmpegSource = URL(string: "https://github.com/EcomswiftLLC/ffmpeg-ios-lgpl")!
}

/// "Report an ad" in Settings: an email to support with the app name in the subject. When no mail app can take the
/// link, Settings shows the address with a Copy button instead, so the row always does something.
enum ReportAd {
    static let address = "support@ecomswiftllc.com"
    static let subject = "Report an ad (Shrinkly)"
    static let body = "What did the ad show, and roughly when did you see it? A screenshot helps if you have one.\n\n"

    static var mailURL: URL {
        var c = URLComponents()
        c.scheme = "mailto"
        c.path = address
        c.queryItems = [URLQueryItem(name: "subject", value: subject), URLQueryItem(name: "body", value: body)]
        return c.url!
    }
}

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @EnvironmentObject private var ads: AdsManager
    @EnvironmentObject private var history: HistoryStore
    @State private var confirmReset = false
    @State private var showReportAdAddress = false

    private var version: String {
        let v = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let b = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "\(v) (\(b))"
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: SK.Space.l) {
                    group("Help") {
                        link("Support and FAQ", "questionmark.circle", AppLinks.support)
                        divider
                        row("Report an ad", "exclamationmark.bubble") { reportAd() }
                            .accessibilityIdentifier("reportAdRow")
                        divider
                        link("Privacy policy", "hand.raised", AppLinks.privacy)
                        divider
                        link("Terms of use", "doc.text", AppLinks.terms)
                        divider
                        link("Rate Shrinkly", "star", AppLinks.writeReview)
                    }
                    group("Privacy") {
                        if ads.privacyOptionsRequired {
                            row("Ad privacy choices", "slider.horizontal.3") { ads.presentPrivacyOptions() }
                            divider
                        }
                        row("Clear \"saved\" counter and recent list", "arrow.counterclockwise") { confirmReset = true }
                    }
                    group("Open-source licences") {
                        NavigationLink {
                            LicencesView()
                        } label: {
                            rowLabel("Licences and source code", "chevron.left.forwardslash.chevron.right")
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("licencesRow")
                    }
                    Text("Shrinkly is free. Its only ad is a banner on the Home screen.")
                        .font(SK.Font.caption).foregroundStyle(SK.Palette.mist)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityIdentifier("adDisclosure")
                    Text("Shrinkly \(version)\nMade by Ecom Swift LLC")
                        .font(SK.Font.caption).foregroundStyle(SK.Palette.mist)
                        .frame(maxWidth: .infinity)
                        .multilineTextAlignment(.center)
                }
                .padding(SK.Space.m)
                .skReadable()
            }
            .skBackground()
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("Done") { dismiss() } } }
            .confirmationDialog("Clear the saved counter and recent list?", isPresented: $confirmReset, titleVisibility: .visible) {
                Button("Clear", role: .destructive) { history.reset() }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("Your videos are not touched.")
            }
            .alert("Report an ad", isPresented: $showReportAdAddress) {
                Button("Copy address") { UIPasteboard.general.string = ReportAd.address }
                Button("OK", role: .cancel) {}
            } message: {
                Text("Mail isn't set up on this device. Email \(ReportAd.address) and tell us what the ad showed.")
            }
        }
        .preferredColorScheme(.dark)
    }

    private func reportAd() {
        openURL(ReportAd.mailURL) { accepted in
            if !accepted { showReportAdAddress = true }
        }
    }

    private var divider: some View { SKHairline().padding(.leading, 52) }

    private func group<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: SK.Space.s) {
            SKSectionTitle(text: title)
            SKCard(padding: 0) { VStack(spacing: 0) { content() } }
        }
    }

    private func rowLabel(_ title: String, _ symbol: String) -> some View {
        HStack(spacing: 14) {
            Image(systemName: symbol).frame(width: 24).foregroundStyle(SK.Palette.champagne).accessibilityHidden(true)
            Text(title).font(SK.Font.body).foregroundStyle(SK.Palette.ivory)
            Spacer()
            Image(systemName: "chevron.right").font(.caption).foregroundStyle(SK.Palette.mist).accessibilityHidden(true)
        }
        .padding(SK.Space.m)
        .frame(minHeight: 50)
        .contentShape(Rectangle())
    }

    private func row(_ title: String, _ symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) { rowLabel(title, symbol) }.buttonStyle(.plain)
    }

    private func link(_ title: String, _ symbol: String, _ url: URL) -> some View {
        row(title, symbol) { openURL(url) }
    }
}

struct LicencesView: View {
    @Environment(\.openURL) private var openURL
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: SK.Space.m) {
                Text("Shrinkly uses open-source software.")
                    .font(SK.Font.title(22)).foregroundStyle(SK.Palette.ivory)
                Text("""
                FFmpeg (libavformat, libavcodec, libavfilter, libswscale, libswresample, libavutil) is licensed under the GNU Lesser General Public License, version 2.1 or later. Shrinkly includes it as a separate dynamic framework (FFmpegLGPL.framework), built without any GPL or non-free parts, so you can replace it with your own build of the same libraries.

                Bundled with it: libvpx, libopus, libvorbis, libtheora and libogg, libwebp and dav1d (BSD licences) and LAME (GNU LGPL, version 2 or later). Their copyright notices and the full licence texts are on the licences page linked below.

                How Shrinkly encodes: videos iOS reads by itself (such as MP4 and MOV) are encoded by Apple's AVFoundation, as H.264 or HEVC with the hardware encoder and AAC sound with Apple's AAC encoder. Videos read with FFmpeg (such as MKV, AVI and WebM) get the same hardware H.264 or HEVC encoder, through FFmpeg, and their sound is encoded as AAC by FFmpeg's own AAC encoder (part of libavcodec, LGPL). No x264, x265 or fdk-aac is included.

                The exact versions, the build script and the complete source are published at github.com/EcomswiftLLC/ffmpeg-ios-lgpl. You can also ask for the source by email at support@ecomswiftllc.com for three years after you received this app.

                FFmpeg is a trademark of Fabrice Bellard, originator of the FFmpeg project. Shrinkly is not affiliated with the FFmpeg project.

                Ads are provided by Google AdMob (Google Mobile Ads SDK and User Messaging Platform), used under Google's terms.
                """)
                .font(SK.Font.callout).foregroundStyle(SK.Palette.mist)
                .fixedSize(horizontal: false, vertical: true)
                Button { openURL(AppLinks.ffmpegSource) } label: {
                    Label("Open the source repository", systemImage: "arrow.up.right.square").frame(maxWidth: .infinity)
                }
                .buttonStyle(.skSecondaryWide)
                Button { openURL(AppLinks.licences) } label: {
                    Label("Full licence texts", systemImage: "doc.text").frame(maxWidth: .infinity)
                }
                .buttonStyle(.skSecondaryWide)
            }
            .padding(SK.Space.m)
            .skReadable()
        }
        .skBackground()
        .navigationTitle("Licences")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct FormatsView: View {
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: SK.Space.m) {
                    Text("Shrinkly opens many video formats and saves a compact MP4.")
                        .font(SK.Font.title(22)).foregroundStyle(SK.Palette.ivory)
                    SKCard(padding: 0) {
                        VStack(spacing: 0) {
                            ForEach(Array(FormatSupport.promised.enumerated()), id: \.offset) { index, entry in
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(entry.group).font(SK.Font.label).foregroundStyle(SK.Palette.champagne)
                                    Text(entry.formats).font(SK.Font.callout).foregroundStyle(SK.Palette.ivory)
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(SK.Space.m)
                                if index < FormatSupport.promised.count - 1 { SKHairline() }
                            }
                        }
                    }
                    SKCard {
                        VStack(alignment: .leading, spacing: SK.Space.s) {
                            Text("What you get").font(SK.Font.label).foregroundStyle(SK.Palette.champagne)
                            Text("MP4 with H.264 (plays everywhere) or HEVC (smaller). Hardware-accelerated, so it is fast and gentle on the battery.")
                                .font(SK.Font.callout).foregroundStyle(SK.Palette.ivory)
                        }
                    }
                    Label("Videos protected by DRM, such as purchased or rented movies, can't be changed by any app. Your own recordings always work.",
                          systemImage: "lock.shield")
                        .font(SK.Font.caption).foregroundStyle(SK.Palette.mist)
                }
                .padding(SK.Space.m)
                .skReadable()
            }
            .skBackground()
            .navigationTitle("Formats")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("Done") { dismiss() } } }
        }
        .preferredColorScheme(.dark)
    }
}

import SwiftUI

/// The clips built into the app, so anyone can try Shrinkly without a video of their own.
struct SamplesSheet: View {
    var onPick: (SampleClip) -> Void
    @Environment(\.dismiss) private var dismiss

    private let clips = SampleClips.all()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: SK.Space.m) {
                    Text("Choose a clip to compress.")
                        .font(SK.Font.callout).foregroundStyle(SK.Palette.mist)
                    SKCard(padding: 0) {
                        VStack(spacing: 0) {
                            ForEach(Array(clips.enumerated()), id: \.element.id) { index, clip in
                                SampleRow(clip: clip) {
                                    onPick(clip)
                                    dismiss()
                                }
                                if index < clips.count - 1 { SKHairline().padding(.leading, SK.Space.m) }
                            }
                        }
                    }
                    Text("Footage from Pexels, used under the Pexels License.")
                        .font(SK.Font.caption).foregroundStyle(SK.Palette.mist)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(SK.Space.m)
                .skReadable()
            }
            .skBackground()
            .navigationTitle("Sample clips")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } } }
        }
        .preferredColorScheme(.dark)
    }
}

private struct SampleRow: View {
    let clip: SampleClip
    let action: () -> Void
    @State private var thumbnail: UIImage?
    @State private var facts = ""

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                ClipThumbnail(image: thumbnail)
                    .frame(width: 96, height: 64)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                VStack(alignment: .leading, spacing: 3) {
                    Text(clip.title).font(SK.Font.label).foregroundStyle(SK.Palette.ivory)
                    if !facts.isEmpty {
                        Text(facts).font(SK.Font.caption).foregroundStyle(SK.Palette.mist)
                    }
                    Text(clip.credit).font(SK.Font.caption).foregroundStyle(SK.Palette.mist)
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").font(.caption).foregroundStyle(SK.Palette.mist).accessibilityHidden(true)
            }
            .padding(SK.Space.m)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("sample-\(clip.id)")
        .task {
            guard let info = try? await MediaProbe.load(url: clip.url) else { return }
            facts = "\(info.shortLabel), \(Format.duration(info.duration)), \(ByteFormat.string(info.fileSize))"
            thumbnail = await Thumbnailer.image(for: info, at: min(1, info.duration / 2), maxDimension: 320)
        }
    }
}

//  MediaViewerView.swift
//  Telegnam

import SwiftUI
import AVKit

struct MediaViewerView: View {
    let message: Message
    @Binding var isPresented: Bool

    @State private var scale: CGFloat = 1.0
    @State private var lastScale: CGFloat = 1.0
    @State private var offset: CGSize = .zero
    @State private var lastOffset: CGSize = .zero
    @GestureState private var dragOffset: CGSize = .zero

    var body: some View {
        ZStack {
            // Black background
            Color.black
                .ignoresSafeArea()

            // Media content
            VStack {
                Spacer()

                switch message.content {
                case .photo(let photoContent):
                    PhotoViewer(photoContent: photoContent)
                        .scaleEffect(scale)
                        .offset(x: offset.width + dragOffset.width, y: offset.height + dragOffset.height)
                        .gesture(
                            MagnificationGesture()
                                .onChanged { value in
                                    scale = lastScale * value
                                }
                                .onEnded { value in
                                    lastScale = scale
                                    // Reset if zoomed out too much
                                    if scale < 1.0 {
                                        withAnimation(.spring()) {
                                            scale = 1.0
                                            lastScale = 1.0
                                        }
                                    }
                                    // Limit max zoom
                                    if scale > 4.0 {
                                        withAnimation(.spring()) {
                                            scale = 4.0
                                            lastScale = 4.0
                                        }
                                    }
                                }
                        )
                        .gesture(
                            DragGesture()
                                .updating($dragOffset) { value, state, _ in
                                    state = value.translation
                                }
                                .onEnded { value in
                                    offset.width += value.translation.width
                                    offset.height += value.translation.height
                                    lastOffset = offset

                                    // Close if dragged down significantly
                                    if value.translation.height > 100 && scale <= 1.0 {
                                        isPresented = false
                                    }

                                    // Reset position if zoomed out
                                    if scale <= 1.0 {
                                        withAnimation(.spring()) {
                                            offset = .zero
                                            lastOffset = .zero
                                        }
                                    }
                                }
                        )
                        .onTapGesture(count: 2) {
                            // Double tap to zoom
                            withAnimation(.spring()) {
                                if scale > 1.0 {
                                    scale = 1.0
                                    lastScale = 1.0
                                    offset = .zero
                                    lastOffset = .zero
                                } else {
                                    scale = 2.5
                                    lastScale = 2.5
                                }
                            }
                        }

                case .video(let videoContent):
                    VideoViewer(videoContent: videoContent)

                default:
                    Text("Unsupported media type")
                        .foregroundColor(.white)
                }

                Spacer()

                // Caption if exists
                if let caption = captionText {
                    Text(caption)
                        .font(TelegramFonts.body)
                        .foregroundColor(.white)
                        .padding()
                        .background(Color.black.opacity(0.5))
                }
            }

            // Close button
            VStack {
                HStack {
                    Spacer()

                    Button(action: { isPresented = false }) {
                        Image(systemName: "xmark")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(width: 44, height: 44)
                            .background(Color.black.opacity(0.5))
                            .clipShape(Circle())
                    }
                    .padding()
                }

                Spacer()
            }
        }
        .statusBar(hidden: true)
    }

    private var captionText: String? {
        switch message.content {
        case .photo(let photoContent):
            return photoContent.caption
        case .video(let videoContent):
            return videoContent.caption
        default:
            return nil
        }
    }
}

struct PhotoViewer: View {
    let photoContent: PhotoContent
    @State private var image: UIImage?

    var body: some View {
        Group {
            if let image = image {
                Image(uiImage: image)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
            } else {
                ProgressView()
                    .progressViewStyle(.circular)
                    .tint(.white)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onAppear {
            loadImage()
        }
    }

    private func loadImage() {
        // Try to load from file path
        if let url = URL(string: photoContent.fileId),
           FileManager.default.fileExists(atPath: url.path) {
            if let data = try? Data(contentsOf: url),
               let loadedImage = UIImage(data: data) {
                image = loadedImage
                return
            }
        }

        // Fallback: create placeholder
        image = createPlaceholderImage()
    }

    private func createPlaceholderImage() -> UIImage {
        let size = CGSize(width: 300, height: 300)
        UIGraphicsBeginImageContextWithOptions(size, false, 1.0)
        defer { UIGraphicsEndImageContext() }

        // Fill with blue gradient
        let context = UIGraphicsGetCurrentContext()
        let colors = [
            UIColor(red: 0.31, green: 0.69, blue: 0.96, alpha: 1.0).cgColor,
            UIColor(red: 0.21, green: 0.56, blue: 0.93, alpha: 1.0).cgColor
        ]
        let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(),
                                   colors: colors as CFArray,
                                   locations: [0, 1])!
        context?.drawLinearGradient(gradient,
                                     start: .zero,
                                     end: CGPoint(x: size.width, y: size.height),
                                     options: [])

        // Draw camera icon
        let icon = UIImage(systemName: "camera.fill")
        let iconSize = CGSize(width: 100, height: 100)
        let iconRect = CGRect(
            x: (size.width - iconSize.width) / 2,
            y: (size.height - iconSize.height) / 2,
            width: iconSize.width,
            height: iconSize.height
        )
        icon?.withTintColor(.white).draw(in: iconRect)

        return UIGraphicsGetImageFromCurrentImageContext() ?? UIImage()
    }
}

struct VideoViewer: View {
    let videoContent: VideoContent
    @State private var player: AVPlayer?

    var body: some View {
        Group {
            if let player = player {
                VideoPlayer(player: player)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                VStack(spacing: 20) {
                    Image(systemName: "play.rectangle.fill")
                        .font(.system(size: 60))
                        .foregroundColor(.white)

                    Text("Video")
                        .font(TelegramFonts.headline)
                        .foregroundColor(.white)

                    Text(formatDuration(videoContent.duration))
                        .font(TelegramFonts.body)
                        .foregroundColor(.white.opacity(0.7))
                }
            }
        }
        .onAppear {
            loadVideo()
        }
        .onDisappear {
            player?.pause()
        }
    }

    private func loadVideo() {
        // Try to load from file path
        if let url = URL(string: videoContent.fileId),
           FileManager.default.fileExists(atPath: url.path) {
            player = AVPlayer(url: url)
        }
        // If file doesn't exist, show placeholder (already displayed)
    }

    private func formatDuration(_ seconds: Int) -> String {
        let minutes = seconds / 60
        let remainingSeconds = seconds % 60
        return String(format: "%d:%02d", minutes, remainingSeconds)
    }
}

#Preview {
    MediaViewerView(
        message: Message(
            id: 1,
            chatId: 1,
            senderId: 1,
            content: .photo(PhotoContent(
                fileId: "/tmp/test.jpg",
                width: 1920,
                height: 1080,
                caption: "Beautiful sunset 🌅"
            )),
            date: Date(),
            isOutgoing: true,
            isRead: true,
            replyToMessageId: nil,
            forwardInfo: nil
        ),
        isPresented: .constant(true)
    )
}

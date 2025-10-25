//  LinkPreviewView.swift
//  Telegnam

import SwiftUI

struct LinkPreviewView: View {
    let linkPreview: LinkPreview
    let isOutgoing: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Image preview (if available)
            if let imageUrl = linkPreview.imageUrl {
                LinkPreviewImageView(imageUrl: imageUrl)
                    .frame(height: 200)
                    .frame(maxWidth: .infinity)
                    .clipped()
            }

            // Text content
            VStack(alignment: .leading, spacing: 4) {
                // Site name
                if let siteName = linkPreview.siteName {
                    Text(siteName.uppercased())
                        .font(TelegramFonts.caption)
                        .foregroundColor(isOutgoing ? .white.opacity(0.7) : TelegramColors.blue)
                }

                // Title
                if let title = linkPreview.title {
                    Text(title)
                        .font(TelegramFonts.body)
                        .fontWeight(.semibold)
                        .foregroundColor(isOutgoing ? .white : TelegramColors.primaryText)
                        .lineLimit(2)
                }

                // Description
                if let description = linkPreview.description {
                    Text(description)
                        .font(TelegramFonts.caption)
                        .foregroundColor(isOutgoing ? .white.opacity(0.8) : TelegramColors.secondaryText)
                        .lineLimit(3)
                }

                // URL
                Text(linkPreview.url)
                    .font(TelegramFonts.caption)
                    .foregroundColor(isOutgoing ? .white.opacity(0.6) : TelegramColors.secondaryText)
                    .lineLimit(1)
            }
            .padding(12)
        }
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(isOutgoing ? Color.white.opacity(0.15) : TelegramColors.separator.opacity(0.3))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .strokeBorder(
                    isOutgoing ? Color.white.opacity(0.2) : TelegramColors.separator,
                    lineWidth: 1
                )
        )
    }
}

struct LinkPreviewImageView: View {
    let imageUrl: String
    @State private var image: UIImage?

    var body: some View {
        Group {
            if let image = image {
                Image(uiImage: image)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
            } else {
                Rectangle()
                    .fill(Color.gray.opacity(0.3))
                    .overlay(
                        ProgressView()
                            .progressViewStyle(.circular)
                    )
            }
        }
        .onAppear {
            loadImage()
        }
    }

    private func loadImage() {
        // For mock data, create a placeholder gradient image
        image = createPlaceholderImage()

        // TODO: Load actual image from URL when integrated
        // guard let url = URL(string: imageUrl) else { return }
        // URLSession.shared.dataTask(with: url) { data, _, _ in
        //     if let data = data, let loadedImage = UIImage(data: data) {
        //         DispatchQueue.main.async {
        //             self.image = loadedImage
        //         }
        //     }
        // }.resume()
    }

    private func createPlaceholderImage() -> UIImage {
        let size = CGSize(width: 400, height: 200)
        UIGraphicsBeginImageContextWithOptions(size, false, 1.0)
        defer { UIGraphicsEndImageContext() }

        // Fill with gradient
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

        // Draw link icon
        let icon = UIImage(systemName: "link")
        let iconSize = CGSize(width: 60, height: 60)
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

#Preview {
    VStack(spacing: 20) {
        // Outgoing message with link preview
        LinkPreviewView(
            linkPreview: LinkPreview(
                url: "https://github.com/example/awesome-project",
                title: "Awesome iOS Development Tools",
                description: "A curated list of awesome iOS development tools, libraries and resources that help developers build better apps.",
                imageUrl: "https://example.com/image.jpg",
                siteName: "GitHub"
            ),
            isOutgoing: true
        )
        .frame(width: 300)
        .padding()
        .background(TelegramColors.outgoingBubble)
        .cornerRadius(18)

        // Incoming message with link preview
        LinkPreviewView(
            linkPreview: LinkPreview(
                url: "https://www.example.com/article",
                title: "Interesting Article Title That Can Be Long",
                description: "This is a longer description that shows how the link preview handles multiple lines of text. It should be limited to about 3 lines.",
                imageUrl: nil,
                siteName: "Example Site"
            ),
            isOutgoing: false
        )
        .frame(width: 300)
        .padding()
        .background(TelegramColors.incomingBubble)
        .cornerRadius(18)
    }
    .padding()
}

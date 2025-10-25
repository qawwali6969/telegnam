//  MediaPickerView.swift
//  Telegnam

import SwiftUI
import PhotosUI

struct MediaPickerView: View {
    let chatId: Int64
    @Binding var isPresented: Bool
    @StateObject private var tdLibService = TDLibService.shared

    @State private var selectedItems: [PhotosPickerItem] = []
    @State private var selectedImages: [UIImage] = []
    @State private var caption: String = ""

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Selected media preview
                if !selectedImages.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(Array(selectedImages.enumerated()), id: \.offset) { index, image in
                                ZStack(alignment: .topTrailing) {
                                    Image(uiImage: image)
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 120, height: 120)
                                        .clipShape(RoundedRectangle(cornerRadius: 12))

                                    Button(action: {
                                        selectedImages.remove(at: index)
                                        selectedItems.remove(at: index)
                                    }) {
                                        Image(systemName: "xmark.circle.fill")
                                            .font(.title3)
                                            .foregroundColor(.white)
                                            .background(Circle().fill(Color.black.opacity(0.5)))
                                    }
                                    .padding(8)
                                }
                            }
                        }
                        .padding()
                    }
                    .frame(height: 140)
                    .background(Color(.systemGray6))

                    // Caption
                    TextField("Add a caption...", text: $caption, axis: .vertical)
                        .textFieldStyle(.roundedBorder)
                        .padding()
                }

                // Media type selector
                List {
                    Section {
                        PhotosPicker(
                            selection: $selectedItems,
                            maxSelectionCount: 10,
                            matching: .images
                        ) {
                            Label("Photo Library", systemImage: "photo.on.rectangle")
                        }
                        .onChange(of: selectedItems) { oldValue, newValue in
                            loadSelectedImages()
                        }

                        PhotosPicker(
                            selection: $selectedItems,
                            maxSelectionCount: 1,
                            matching: .videos
                        ) {
                            Label("Video Library", systemImage: "video")
                        }

                        Button(action: { }) {
                            Label("Take Photo", systemImage: "camera")
                        }

                        Button(action: { }) {
                            Label("Take Video", systemImage: "video.fill")
                        }
                    }

                    Section {
                        Button(action: { }) {
                            Label("Document", systemImage: "doc")
                        }

                        Button(action: { }) {
                            Label("Location", systemImage: "location")
                        }

                        Button(action: { }) {
                            Label("Contact", systemImage: "person")
                        }

                        Button(action: { }) {
                            Label("Poll", systemImage: "chart.bar")
                        }
                    }
                }
            }
            .navigationTitle("Send Media")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        isPresented = false
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Send") {
                        sendMedia()
                    }
                    .disabled(selectedImages.isEmpty)
                }
            }
        }
    }

    private func loadSelectedImages() {
        Task {
            selectedImages = []

            for item in selectedItems {
                if let data = try? await item.loadTransferable(type: Data.self),
                   let image = UIImage(data: data) {
                    selectedImages.append(image)
                }
            }
        }
    }

    private func sendMedia() {
        guard !selectedImages.isEmpty else { return }

        print("📷 Sending \(selectedImages.count) photo(s) to chat \(chatId)")

        // Send each selected image
        for image in selectedImages {
            if let path = saveImageToTemp(image) {
                // Send via TDLib
                tdLibService.sendPhotoMessage(
                    to: chatId,
                    photoPath: path,
                    caption: caption.isEmpty ? nil : caption
                )
            }
        }

        isPresented = false
    }

    private func saveImageToTemp(_ image: UIImage) -> String? {
        guard let data = image.jpegData(compressionQuality: 0.8) else { return nil }

        let tempDir = FileManager.default.temporaryDirectory
        let filename = UUID().uuidString + ".jpg"
        let fileURL = tempDir.appendingPathComponent(filename)

        do {
            try data.write(to: fileURL)
            return fileURL.path
        } catch {
            print("❌ Failed to save image: \(error)")
            return nil
        }
    }
}

#Preview {
    MediaPickerView(chatId: 1, isPresented: .constant(true))
}

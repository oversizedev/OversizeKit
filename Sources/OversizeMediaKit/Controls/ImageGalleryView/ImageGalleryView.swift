//
// Copyright © 2023 Alexander Romanov
// ImageGalleryView.swift
//

import OversizeUI
import SwiftUI

public struct ImageGallery: View {
    private let title: String
    private let images: [Image]
    @State private var isShowPhoto: Bool = false
    @State private var selection: Int = 0

    public init(title: String = "Photos", images: [Image]) {
        self.title = title
        self.images = images
    }

    public var body: some View {
        Layout(title) {
            if images.isEmpty {
                Text("Not photos")
                    .title3()
                    .onSurfacePrimary()
            } else {
                #if os(iOS)
                ImageGridView(images, columnCount: .constant(3), tapAction: { index in
                    selection = index
                    isShowPhoto = true
                })
                #endif
            }
        }
        #if os(iOS)
        .photoOverlay(isPresent: $isShowPhoto, selection: $selection, photos: images)
        #endif
    }
}

#Preview {
    NavigationStack {
        ImageGallery(images: [])
    }
}

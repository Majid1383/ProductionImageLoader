//
//  AsyncCachedImage.swift
//  ProductionImageLoader
//
//  Created by Abdul Majid Shaikh on 08/06/26.
//

import SwiftUI

struct AsyncCachedImage: View {
    
    let url : URL
    let targetSize: CGSize
    
    @StateObject private var viewModel = CachedImageViewModel()
    
    
    var body: some View {
        Group {
            
            if let image = viewModel.image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            }else if viewModel.isLoading {
                ProgressView() // Placeholder while loading
                    .frame(width: targetSize.width, height: targetSize.height)
            } else {
                Color.gray.opacity(0.3) // Fallback placeholder
                    .frame(width: targetSize.width, height: targetSize.height)
            }
        }
        .frame(width: targetSize.width, height: targetSize.height)
        .clipped()
        .onAppear{
            viewModel.fetchImage(from: url, targetSize: targetSize)
        }
        .onDisappear {
            viewModel.cancelGLoad()
        }
    }
}

//#Preview {
//    AsyncCachedImage()
//}

//
//  ProductionImageLoader.swift
//  ProductionImageLoader
//
//  Created by Abdul Majid Shaikh on 08/06/26.
//

import SwiftUI


actor ProductionImageLoader {
    
    static let shared = ProductionImageLoader()
    private init() {}
    
    private var imageCache : [URL : UIImage] = [:]
    private var activeTask : [URL : Task<UIImage,Error>] = [:]
    
    func loadImage(from url : URL, targetSize : CGSize) async throws -> UIImage {
        
        if let cacheImage = imageCache[url] {
            return cacheImage
        }
        
        if let existingImage = activeTask[url] {
            return try await existingImage.value
        }
        
        let task = Task {
            let (data, _) = try await URLSession.shared.data(from: url)
            
            guard let downsampledImage = self.downsample(imageData: data, to: targetSize) else {
                throw NSError(domain: "ImageLoader", code: -1, userInfo: [NSLocalizedDescriptionKey: "Downsampling failed"])
            }
            
            return downsampledImage
        }
        
        activeTask[url] = task
        defer { activeTask[url] = nil }
        
        do {
            
            let image = try await task.value
            imageCache[url] = image
            return image
            
        }catch {
            throw error
        }
    }
    
    
    private func downsample(imageData: Data, to pointSize: CGSize) -> UIImage? {
        
        let imageSourceOperation = [kCGImageSourceShouldCache: false] as CFDictionary
        
        guard let imageSource = CGImageSourceCreateWithData(imageData as CFData, imageSourceOperation) else {return nil}
        
        let scale = UIScreen.main.scale
        
        let maxDimensionInPixels = max(pointSize.width, pointSize.height) * scale
        
        let downsampleOptions = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceShouldCacheImmediately: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: maxDimensionInPixels
        ] as CFDictionary
        
        guard let downsampledImage = CGImageSourceCreateThumbnailAtIndex(imageSource, 0, downsampleOptions) else { return nil }
        
        
        return UIImage(cgImage: downsampledImage)
    }
}




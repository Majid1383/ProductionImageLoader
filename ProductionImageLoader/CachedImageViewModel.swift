//
//  CachedImageViewModel.swift
//  ProductionImageLoader
//
//  Created by Abdul Majid Shaikh on 08/06/26.
//

import Foundation
import Combine
import UIKit

@MainActor
class CachedImageViewModel : ObservableObject {
    
    @Published var image : UIImage? = nil
    @Published var isLoading = false
    
    
    private var currentTask: Task<Void,Never>? = nil
    
    func fetchImage(from url: URL, targetSize: CGSize) {
        isLoading = true
        
        // Cancel any existing task if this view is being reused rapidly in a list
        currentTask?.cancel()
        
        currentTask = Task {
            do {
                let downloadedImage = try await ProductionImageLoader.shared.loadImage(from: url, targetSize: targetSize)
                // Check for cancellation before updating UI state
                if !Task.isCancelled {
                    self.image = downloadedImage
                    self.isLoading = false
                }
            } catch {
                if !Task.isCancelled {
                    self.isLoading = false
                    print("Error loading image: \(error.localizedDescription)")
                }
            }
        }
    }
    
    func cancelGLoad() {
        currentTask?.cancel()
        currentTask = nil
    }
}

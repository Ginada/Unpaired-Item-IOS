//
//  ImageHelper.swift
//  Unpaired-Item-IOS
//
//  Created by Gina Adamova on 2025-10-15.
//

import SwiftUI
import Foundation
import UIKit

// MARK: - Image Cache
@MainActor
class ImageCache {
    static let shared = ImageCache()
    private var cache = NSCache<NSString, UIImage>()
    
    private init() {
        // Configure cache limits to prevent excessive memory usage
        cache.countLimit = 50  // Max 50 images
        cache.totalCostLimit = 50 * 1024 * 1024  // Max 50MB
    }
    
    func getImage(forKey key: String) -> UIImage? {
        return cache.object(forKey: key as NSString)
    }
    
    func setImage(_ image: UIImage, forKey key: String) {
        cache.setObject(image, forKey: key as NSString)
    }
    
    func clearCache() {
        cache.removeAllObjects()
    }
}

extension Image {
    @MainActor
    init(packageResource name: String) {
        let imageName = name.hasSuffix(".png") ? name : "\(name).png"
        
        // Try to get from cache first
        if let cachedImage = ImageCache.shared.getImage(forKey: imageName) {
            self.init(uiImage: cachedImage)
            return
        }
        
        // Load from bundle
        if let uiImage = UIImage(named: imageName, in: Bundle.module, compatibleWith: nil) {
            // Cache the image for reuse
            ImageCache.shared.setImage(uiImage, forKey: imageName)
            self.init(uiImage: uiImage)
            return
        }
        
        // Fallback: create a placeholder or SF Symbol
        print("⚠️ Could not find image: \(imageName) in bundle")
        self.init(systemName: "questionmark.circle")
    }
}

//
//  ImageHelper.swift
//  Unpaired-Item-IOS
//
//  Created by Gina Adamova on 2025-10-15.
//

import SwiftUI
import Foundation

import UIKit

extension Image {
    init(packageResource name: String) {
        // Debug: Print bundle contents
        if let bundle = Bundle.module.resourceURL {
            print("📁 Bundle resource URL: \(bundle)")
            do {
                let contents = try FileManager.default.contentsOfDirectory(atPath: bundle.path)
                print("📋 Bundle contents: \(contents)")
            } catch {
                print("❌ Error reading bundle: \(error)")
            }
        }
        
        // Try to load from the module bundle with explicit file extension
        let imageName = name.hasSuffix(".png") ? name : "\(name).png"
        
        if let uiImage = UIImage(named: imageName, in: Bundle.module, compatibleWith: nil) {
            self.init(uiImage: uiImage)
            return
        }
        
        // Fallback: create a placeholder or SF Symbol
        print("⚠️ Could not find image: \(imageName) in bundle")
        self.init(systemName: "questionmark.circle")
    }
}

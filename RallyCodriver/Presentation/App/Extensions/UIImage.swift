// Copyright ©2023 Rally Solutions. All rights reserved.

import UIKit
import CoreGraphics

extension UIImage {
    enum ContentMode {
        case contentFill
        case contentAspectFill
        case contentAspectFit
    }
    
    /// Resize image with ScaleAspectFit mode and given size.
    ///
    /// - Parameter dimension: width or length of the image output.
    /// - Parameter resizeFramework: Technique for image resizing: UIKit / CoreImage / CoreGraphics / ImageIO / Accelerate.
    /// - Returns: Resized image.
    
    func resizeWithScaleAspectFitMode(to targetSize: CGSize) -> UIImage? {
        if self.size.width <= targetSize.width && self.size.height <= targetSize.height { return self }
        
        let widthRatio  = targetSize.width  / size.width
        let heightRatio = targetSize.height / size.height
        
        var newSize: CGSize
        if(widthRatio > heightRatio) {
            newSize = CGSize(width: size.width * heightRatio, height: size.height * heightRatio)
        } else {
            newSize = CGSize(width: size.width * widthRatio,  height: size.height * widthRatio)
        }
        
        return resize(to: newSize)
    }
    
    /// Resize image to given size.
    ///
    /// - Parameter size: Size of the image output.
    /// - Parameter contentMode: Content mode it should apply. (contentFill, contentAspectFit, contentAspectFill)
    /// - Returns: Resized image.
    func resize(to size: CGSize, contentMode: ContentMode = .contentAspectFit) -> UIImage? {
        let aspectWidth = size.width / self.size.width
        let aspectHeight = size.height / self.size.height
        
        switch contentMode {
            case .contentFill:
                return resize(withSize: size)
            case .contentAspectFit:
                let aspectRatio = min(aspectWidth, aspectHeight)
                return resize(withSize: CGSize(width: self.size.width * aspectRatio, height: self.size.height * aspectRatio))
            case .contentAspectFill:
                let aspectRatio = max(aspectWidth, aspectHeight)
                return resize(withSize: CGSize(width: self.size.width * aspectRatio, height: self.size.height * aspectRatio))
        }
    }
    
    private func resize(withSize size: CGSize) -> UIImage? {
        UIGraphicsBeginImageContextWithOptions(size, false, self.scale)
        defer { UIGraphicsEndImageContext() }
        draw(in: CGRect(x: 0.0, y: 0.0, width: size.width, height: size.height))
        return UIGraphicsGetImageFromCurrentImageContext()
    }
    
    /// Compress image to expected KB size.
    ///
    /// - Parameter expectedSizeInKb: Size of the image in KB.
    /// - Returns: Compressed data.
    func compressTo(_ expectedSizeInKb: Int) -> Data? {
        let sizeInBytes = expectedSizeInKb * 1024
        var needCompress: Bool = true
        var imgData: Data?
        var compressingValue: CGFloat = 1.0
        while (needCompress && compressingValue > 0.0) {
            guard let data: Data = self.jpegData(compressionQuality: compressingValue) else {
                return nil
            }
            imgData = data
            if data.count < sizeInBytes {
                needCompress = false
            } else {
                compressingValue -= 0.1
            }
        }
        
        if let data = imgData {
            if (data.count < sizeInBytes || data.isNotEmpty) {
                return data
            }
        }
        return nil
    }
}

extension CGContext {
    func changeToTopLeftCoordinateSystem() {
        translateBy(x: 0, y: boundingBoxOfClipPath.size.height)
        scaleBy(x: 1, y: -1)
    }
}

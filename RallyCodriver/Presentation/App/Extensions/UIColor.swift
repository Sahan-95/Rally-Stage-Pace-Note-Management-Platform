// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

extension UIColor {
    public convenience init(hex: String, alpha: CGFloat = 1) {
        var hexFormatted: String = hex.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        
        if hexFormatted.hasPrefix("#") {
            hexFormatted = String(hexFormatted.dropFirst())
        }
        
        assert(hexFormatted.count == 6, "Invalid hex code used.")
        
        var rgbValue: UInt64 = 0
        Scanner(string: hexFormatted).scanHexInt64(&rgbValue)
        
        self.init(red: CGFloat((rgbValue & 0xFF0000) >> 16) / 255.0,
                  green: CGFloat((rgbValue & 0x00FF00) >> 8) / 255.0,
                  blue: CGFloat(rgbValue & 0x0000FF) / 255.0,
                  alpha: alpha)
    }
    
    var hex: String? {
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        var alpha: CGFloat = 0
        
        let multiplier = CGFloat(255.999999)
        
        guard self.getRed(&red, green: &green, blue: &blue, alpha: &alpha) else {
            return nil
        }
        
        if alpha == 1.0 {
            return String(
                format: "%02lX%02lX%02lX",
                Int(red * multiplier),
                Int(green * multiplier),
                Int(blue * multiplier)
            )
        } else {
            return String(
                format: "%02lX%02lX%02lX%02lX",
                Int(red * multiplier),
                Int(green * multiplier),
                Int(blue * multiplier),
                Int(alpha * multiplier)
            )
        }
    }

    func toColor() -> Color {
        Color(self)
    }
}

extension Color {
    func uiColor() -> UIColor {
        if #available(iOS 14.0, *) {
            return UIColor(self)
        }
        
        let scanner = Scanner(string: description.trimmingCharacters(in: .alphanumerics.inverted))
        var hexNumber: UInt64 = 0
        var r: CGFloat = 0.0, g: CGFloat = 0.0, b: CGFloat = 0.0, a: CGFloat = 0.0
        
        let result = scanner.scanHexInt64(&hexNumber)
        if result {
            r = CGFloat((hexNumber & 0xFF000000) >> 24) / 255
            g = CGFloat((hexNumber & 0x00FF0000) >> 16) / 255
            b = CGFloat((hexNumber & 0x0000FF00) >> 8) / 255
            a = CGFloat(hexNumber & 0x000000FF) / 255
        }
        
        return UIColor(red: r, green: g, blue: b, alpha: a)
    }

    func contrastColor(for color: Color, contrastColor secondary: Color) -> Color {
        var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0
        UIColor(color).getRed(&red, green: &green, blue: &blue, alpha: nil)

        let luminance = (0.299 * red + 0.587 * green + 0.114 * blue)
        return luminance > 0.5 ? self : secondary
    }
    
    init(hex string: String) {
        var string: String = string.trimmingCharacters(in: .whitespacesAndNewlines)
        if string.hasPrefix("#") {
            _ = string.removeFirst()
        }
        
        // Double the last value if incomplete hex
        if !string.count.isMultiple(of: 2), let last = string.last {
            string.append(last)
        }
        
        // Fix invalid values
        if string.count > 8 {
            string = String(string.prefix(8))
        }
        
        // Scanner creation
        let scanner = Scanner(string: string)
        
        var color: UInt64 = 0
        scanner.scanHexInt64(&color)
        
        if string.count == 2 {
            let mask = 0xFF
            
            let g = Int(color) & mask
            
            let gray = Double(g) / 255.0
            
            self.init(.sRGB, red: gray, green: gray, blue: gray, opacity: 1)
            
        } else if string.count == 4 {
            let mask = 0x00FF
            
            let g = Int(color >> 8) & mask
            let a = Int(color) & mask
            
            let gray = Double(g) / 255.0
            let alpha = Double(a) / 255.0
            
            self.init(.sRGB, red: gray, green: gray, blue: gray, opacity: alpha)
            
        } else if string.count == 6 {
            let mask = 0x0000FF
            let r = Int(color >> 16) & mask
            let g = Int(color >> 8) & mask
            let b = Int(color) & mask
            
            let red = Double(r) / 255.0
            let green = Double(g) / 255.0
            let blue = Double(b) / 255.0
            
            self.init(.sRGB, red: red, green: green, blue: blue, opacity: 1)
            
        } else if string.count == 8 {
            let mask = 0x000000FF
            let r = Int(color >> 24) & mask
            let g = Int(color >> 16) & mask
            let b = Int(color >> 8) & mask
            let a = Int(color) & mask
            
            let red = Double(r) / 255.0
            let green = Double(g) / 255.0
            let blue = Double(b) / 255.0
            let alpha = Double(a) / 255.0
            
            self.init(.sRGB, red: red, green: green, blue: blue, opacity: alpha)
            
        } else {
            self.init(.sRGB, red: 1, green: 1, blue: 1, opacity: 1)
        }
    }
    
    // MARK: Load from configuration
    public static var colorPrimary: Color = Color("color_primary")
    public static var colorSecondary: Color = Color("color_secondary")
    public static var colorTextPrimary: Color = Color("color_text_primary")
    public static var colorTextSecondary: Color = Color("color_text_secondary")

    // MARK: Default colors
    public static var colorBackgroundGrayLight: Color { Color("color_background_gray_light") }
    public static var colorBackgroundGrayDarkerLight: Color { Color("color_background_gray_darker_light") }
    public static var colorBackgroundBrokenWhite: Color { Color("color_background_broken_white") }
    public static var colorBackgroundGray: Color { Color("color_background_gray") }
    public static var colorBackgroundLightest: Color { Color("color_background_lightest") }
    public static var colorHeaderUser: Color { Color("color_header_user") }
    public static var colorTextTabbar: Color { Color("color_text_tabbar") }
    public static var colorGreen: Color { Color("color_green") }
    public static var colorRed: Color { Color("color_red") }
    public static var colorBlue: Color { Color("color_blue") }

    // MARK: Grays
    public static var grayLightest: Color { Color("color_gray_lightest") }
    public static var grayLight: Color { Color("color_gray_light") }
    public static var grayMedium: Color { Color("color_gray_medium") }
    public static var grayMediumDark: Color { Color("color_gray_medium_dark") }
    public static var grayDark: Color { Color("color_gray_dark") }
    public static var grayDarkest: Color { Color("color_gray_darkest") }
    public static var colorShadow: Color { Color("color_shadow") }

    // MARK: Tool corrector defaults colors
    public static var toolCorrectorWhite: Color { Color("color_corrector_white") }
    public static var toolCorrectorSepia: Color { Color("color_corrector_sepia") }
    public static var toolCorrectorGray: Color { Color("color_corrector_gray") }
    
    // MARK: PDF compatible colors
    public static var colorGreenPDF: Color {
        return Color(red: 85/255, green: 184/255, blue: 0/255)
    }
}

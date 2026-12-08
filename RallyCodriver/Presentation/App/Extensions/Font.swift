// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

enum FontName: String {
    case bold = "Inter-Bold"
    case semibold = "Inter-SemiBold"
    case medium = "Inter-Medium"
    case regular = "Inter-Regular"
    case light = "Inter-Light"
    case monoRegular = "ChivoMono-Regular"
    case monoBold = "ChivoMono-Bold"
    case monoExtraBold = "ChivoMono-ExtraBold"
    case monoMedium = "DroidSans"
}

extension Font {
    static func font(name: FontName, size: CGFloat) -> Font {
        .custom(name.rawValue, fixedSize: size)
    }
    
    public static let bold10: Font = .font(name: .bold, size: 10)
    public static let bold12: Font = .font(name: .bold, size: 12)
    public static let bold14: Font = .font(name: .bold, size: 14)
    public static let bold16: Font = .font(name: .bold, size: 16)
    public static let bold18: Font = .font(name: .bold, size: 18)
    public static let bold20: Font = .font(name: .bold, size: 20)
    public static let bold22: Font = .font(name: .bold, size: 22)
    public static let bold24: Font = .font(name: .bold, size: 24)
    public static let bold26: Font = .font(name: .bold, size: 26)
    public static let bold28: Font = .font(name: .bold, size: 28)
    public static let bold30: Font = .font(name: .bold, size: 30)
    public static let bold36: Font = .font(name: .bold, size: 36)
    public static let bold40: Font = .font(name: .bold, size: 40)
    public static let bold50: Font = .font(name: .bold, size: 50)
    public static let bold60: Font = .font(name: .bold, size: 60)
    public static let bold66: Font = .font(name: .bold, size: 66)
    public static let bold70: Font = .font(name: .bold, size: 70)
    public static let bold76: Font = .font(name: .bold, size: 76)
    public static let bold80: Font = .font(name: .bold, size: 80)
    public static let bold86: Font = .font(name: .bold, size: 86)
    
    public static let semibold10: Font = .font(name: .semibold, size: 10)
    public static let semibold12: Font = .font(name: .semibold, size: 12)
    public static let semibold14: Font = .font(name: .semibold, size: 14)
    public static let semibold16: Font = .font(name: .semibold, size: 16)
    public static let semibold18: Font = .font(name: .semibold, size: 18)
    public static let semibold20: Font = .font(name: .semibold, size: 20)
    public static let semibold22: Font = .font(name: .semibold, size: 22)
    public static let semibold24: Font = .font(name: .semibold, size: 24)
    public static let semibold26: Font = .font(name: .semibold, size: 26)
    public static let semibold28: Font = .font(name: .semibold, size: 28)
    public static let semibold30: Font = .font(name: .semibold, size: 30)
    
    public static let medium10: Font = .font(name: .medium, size: 10)
    public static let medium12: Font = .font(name: .medium, size: 12)
    public static let medium14: Font = .font(name: .medium, size: 14)
    public static let medium16: Font = .font(name: .medium, size: 16)
    public static let medium18: Font = .font(name: .medium, size: 18)
    public static let medium20: Font = .font(name: .medium, size: 20)
    public static let medium22: Font = .font(name: .medium, size: 22)
    public static let medium24: Font = .font(name: .medium, size: 24)
    public static let medium26: Font = .font(name: .medium, size: 26)
    public static let medium28: Font = .font(name: .medium, size: 28)
    public static let medium30: Font = .font(name: .medium, size: 30)
    
    public static let regular10: Font = .font(name: .regular, size: 10)
    public static let regular12: Font = .font(name: .regular, size: 12)
    public static let regular14: Font = .font(name: .regular, size: 14)
    public static let regular16: Font = .font(name: .regular, size: 16)
    public static let regular18: Font = .font(name: .regular, size: 18)
    public static let regular20: Font = .font(name: .regular, size: 20)
    public static let regular22: Font = .font(name: .regular, size: 22)
    public static let regular24: Font = .font(name: .regular, size: 24)
    public static let regular26: Font = .font(name: .regular, size: 26)
    public static let regular28: Font = .font(name: .regular, size: 28)
    public static let regular30: Font = .font(name: .regular, size: 30)
    
    public static let light10: Font = .font(name:.light, size: 10)
    public static let light12: Font = .font(name:.light, size: 12)
    public static let light14: Font = .font(name:.light, size: 14)
    public static let light16: Font = .font(name:.light, size: 16)
    public static let light18: Font = .font(name:.light, size: 18)
    public static let light20: Font = .font(name:.light, size: 20)
    public static let light22: Font = .font(name:.light, size: 22)
    public static let light24: Font = .font(name:.light, size: 24)
    public static let light26: Font = .font(name:.light, size: 26)
    public static let light28: Font = .font(name:.light, size: 28)
    public static let light30: Font = .font(name:.light, size: 30)
    
    public static let monoRegular10: Font = .font(name:.monoRegular, size: 10)
    public static let monoRegular12: Font = .font(name:.monoRegular, size: 12)
    public static let monoRegular14: Font = .font(name:.monoRegular, size: 14)
    public static let monoRegular16: Font = .font(name:.monoRegular, size: 16)
    public static let monoRegular18: Font = .font(name:.monoRegular, size: 18)
    public static let monoRegular20: Font = .font(name:.monoRegular, size: 20)
    public static let monoRegular22: Font = .font(name:.monoRegular, size: 22)
    public static let monoRegular24: Font = .font(name:.monoRegular, size: 24)
    public static let monoRegular26: Font = .font(name:.monoRegular, size: 26)
    public static let monoRegular28: Font = .font(name:.monoRegular, size: 28)
    public static let monoRegular30: Font = .font(name:.monoRegular, size: 30)
    public static let monoRegular32: Font = .font(name:.monoRegular, size: 32)
    public static let monoRegular34: Font = .font(name:.monoRegular, size: 34)
    public static let monoRegular36: Font = .font(name:.monoRegular, size: 36)
    
    public static let monoBold10: Font = .font(name:.monoBold, size: 10)
    public static let monoBold12: Font = .font(name:.monoBold, size: 12)
    public static let monoBold14: Font = .font(name:.monoBold, size: 14)
    public static let monoBold16: Font = .font(name:.monoBold, size: 16)
    public static let monoBold18: Font = .font(name:.monoBold, size: 18)
    public static let monoBold20: Font = .font(name:.monoBold, size: 20)
    public static let monoBold22: Font = .font(name:.monoBold, size: 22)
    public static let monoBold24: Font = .font(name:.monoBold, size: 24)
    public static let monoBold26: Font = .font(name:.monoBold, size: 26)
    public static let monoBold28: Font = .font(name:.monoBold, size: 28)
    public static let monoBold30: Font = .font(name:.monoBold, size: 30)
    public static let monoBold32: Font = .font(name:.monoBold, size: 32)
    public static let monoBold34: Font = .font(name:.monoBold, size: 34)
    public static let monoBold36: Font = .font(name:.monoBold, size: 36)
    
    public static let monoExtraBold10: Font = .font(name:.monoExtraBold, size: 10)
    public static let monoExtraBold12: Font = .font(name:.monoExtraBold, size: 12)
    public static let monoExtraBold14: Font = .font(name:.monoExtraBold, size: 14)
    public static let monoExtraBold16: Font = .font(name:.monoExtraBold, size: 16)
    public static let monoExtraBold18: Font = .font(name:.monoExtraBold, size: 18)
    public static let monoExtraBold20: Font = .font(name:.monoExtraBold, size: 20)
    public static let monoExtraBold22: Font = .font(name:.monoExtraBold, size: 22)
    public static let monoExtraBold24: Font = .font(name:.monoExtraBold, size: 24)
    public static let monoExtraBold26: Font = .font(name:.monoExtraBold, size: 26)
    public static let monoExtraBold28: Font = .font(name:.monoExtraBold, size: 28)
    public static let monoExtraBold30: Font = .font(name:.monoExtraBold, size: 30)
    
    public static let monoMedium10: Font = .font(name:.monoMedium, size: 10)
    public static let monoMedium12: Font = .font(name:.monoMedium, size: 12)
    public static let monoMedium14: Font = .font(name:.monoMedium, size: 14)
    public static let monoMedium16: Font = .font(name:.monoMedium, size: 16)
    public static let monoMedium18: Font = .font(name:.monoMedium, size: 18)
    public static let monoMedium20: Font = .font(name:.monoMedium, size: 20)
    public static let monoMedium22: Font = .font(name:.monoMedium, size: 22)
    public static let monoMedium24: Font = .font(name:.monoMedium, size: 24)
    public static let monoMedium26: Font = .font(name:.monoMedium, size: 26)
    public static let monoMedium28: Font = .font(name:.monoMedium, size: 28)
    public static let monoMedium30: Font = .font(name:.monoMedium, size: 30)
    public static let monoMedium32: Font = .font(name:.monoMedium, size: 32)
    public static let monoMedium34: Font = .font(name:.monoMedium, size: 34)
    public static let monoMedium36: Font = .font(name:.monoMedium, size: 36)
}

public extension Font {
    init(uiFont: UIFont) {
        self = Font(uiFont as CTFont)
    }
}

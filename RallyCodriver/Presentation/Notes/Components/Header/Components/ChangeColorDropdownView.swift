// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI
import UIKit

// MARK: - ColorOption Model

struct ColorOption: Identifiable {
    let id: Int
    let color: Color
    let uiColor: UIColor

    static let defaults: [ColorOption] = [
        ColorOption(id: 0, color: .black, uiColor: .black),
        ColorOption(id: 1, color: .red, uiColor: .red),
        ColorOption(id: 2, color: .blue, uiColor: .blue),
        ColorOption(id: 3, color: .green, uiColor: .green)
    ]
}

// MARK: - ChangeColorDropdownView

struct ChangeColorDropdownView: View {
    var options: [ColorOption]
    var selectedOptionId: Int?
    var onSelect: (ColorOption) -> Void

    var body: some View {
        VStack(spacing: .spacing) {
            ForEach(options) { option in
                Button {
                    onSelect(option)
                } label: {
                    Circle()
                        .fill(option.color)
                        .frame(width: .circleSize, height: .circleSize)
                        .overlay(
                            Circle()
                                .stroke(
                                    selectedOptionId == option.id ? Color.colorPrimary : Color.gray.opacity(0.3),
                                    lineWidth: selectedOptionId == option.id ? 3 : 1
                                )
                        )
                }
            }
        }
        .padding(.padding)
        .background(Color.white)
        .cornerRadius(.cornerRadius)
        .shadow(color: .black.opacity(0.15), radius: 6, x: 0, y: 3)
    }
}

// MARK: - Private CGFloat constants
private extension CGFloat {
    static let spacing: CGFloat = 8
    static let circleSize: CGFloat = 30
    static let padding: CGFloat = 8
    static let cornerRadius: CGFloat = 8
}

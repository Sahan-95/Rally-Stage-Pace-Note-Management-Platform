// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

struct DescriptionView: View {
    @Binding var text: String
    var isEditing: Bool
        
    var body: some View {
        ZStack(alignment: .topLeading) {
            Color.white
            TextEditor(text: $text)
                .font(.regular16)
                .foregroundColor(.colorTextTabbar)
                .disabled(!isEditing)
                .padding()

            if text.isEmpty {
                Text(String.stageDescriptionPlaceholder)
                    .font(.regular16)
                    .foregroundColor(.colorTextTabbar.opacity(0.5))
                    .padding(.horizontal)
                    .padding(.vertical, 24)
                    .allowsHitTesting(false)
            }
        }
        .frame(maxWidth: .infinity,
               maxHeight: .infinity)
        .frame(minHeight: 100)
    }
}

struct DescriptionView_Previews: PreviewProvider {
    static var previews: some View {
        DescriptionView(text: .constant(""),
                        isEditing: true)
    }
}

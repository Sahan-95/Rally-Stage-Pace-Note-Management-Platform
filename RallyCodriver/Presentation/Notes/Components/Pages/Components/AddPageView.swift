// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

struct AddPageView: View {
    // MARK: - View objects
    @EnvironmentObject var state: NotesState

    // MARK: - Public properties
    var action: () -> Void

    // MARK: - Body view
    var body: some View {
        Button {
            action()
        } label: {
            VStack {
                ZStack() {
                    Rectangle()
                        .fill(Color.grayLight)
                        .cornerRadius(.cornerRadius)
                        .aspectRatio(.aspectRatio, contentMode: .fit)

                    Image.iconAdd
                        .resizable()
                        .frame(
                            width: fixedWindowSize.proportionalWidth(with: .iconWidthSize),
                            height: fixedWindowSize.proportionalHeight(with: .iconHeightSize)
                        )
                }
                .overlay(
                    content: {
                        RoundedRectangle(cornerRadius: .cornerRadius)
                            .stroke(Color.grayDark, lineWidth: .borderWidth)
                    }
                )

                Text(" ")
                    .font(.bold22)
                    .foregroundColor(.colorTextPrimary)
            }
        }
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let aspectRatio: CGFloat = 0.70
    static let iconHeightSize: CGFloat = 60
    static let iconWidthSize: CGFloat = 60
    static let cornerRadius: CGFloat = 8
    static let borderWidth: CGFloat = 2
}

struct AddPageView_Previews: PreviewProvider {
    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            GeometryReader { geometryProxy in
                AddPageView() {

                }
            }
            .padding(.all, 100)
            .previewDevice(PreviewDevice(rawValue: deviceName))
            .previewDisplayName(deviceName)
        }
    }
}

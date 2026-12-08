// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

struct ConfirmationView: View {
    // MARK: - View objects
    @Environment(\.popupIsPresented) private var popupIsPresented

    // MARK: - Public properties
    var icon: Image? = nil
    var message: String
    var actionCancelTitle: String? = nil
    var actionAcceptTitle: String? = nil
    var onConfirmAccept: (() -> Void)? = nil
    var onConfirmCancel: (() -> Void)? = nil

    // MARK: - View Body
    var body: some View {
        VStack {
            Spacer()

            VStack(spacing: .padding) {
                if let icon {
                    icon
                        .padding(.top)
                }

                Text(message)
                    .font(.medium20)
                    .foregroundColor(.colorTextTabbar)
                    .frame(maxWidth: .infinity)
                    .padding(.top)
                    .padding(.horizontal, .padding * 2)

                HStack(spacing: .padding) {
                    if let actionCancelTitle, actionCancelTitle.isNotEmpty {
                        ActionButton(data: .init(title: actionCancelTitle.uppercased())) {
                            onConfirmCancel?()
                            popupIsPresented?.wrappedValue = false
                        }
                    }

                    if let actionAcceptTitle, actionAcceptTitle.isNotEmpty {
                        ActionButton(data: .init(title: actionAcceptTitle.uppercased())) {
                            onConfirmAccept?()
                            popupIsPresented?.wrappedValue = false
                        }
                    }
                }
            }
            .padding(.vertical)
            .frame(maxWidth: .infinity)
            .background(Color.white)
            .cornerRadius(.cornerRadius)
            .shadow(color: Color.colorShadow, radius: .cornerRadius)

            Spacer()
        }
        .padding(.horizontal, .padding)
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let cornerRadius: CGFloat = 8
    static let padding: CGFloat = 40
}

// MARK: - View Previews
struct ConfirmationView_Previews: PreviewProvider {
    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            GeometryReader { geometryProxy in
                VStack {
                    ConfirmationView(
                        icon: .iconfolder,
                        message: .msgContinueSave,
                        actionCancelTitle: .continue,
                        actionAcceptTitle: .save
                    )
                }
                .frame(maxWidth: .infinity,
                       maxHeight: .infinity,
                       alignment: .center)
            }
            .background(Color.colorBackgroundGrayLight.opacity(0.85))
            .previewDevice(PreviewDevice(rawValue: deviceName))
            .previewDisplayName(deviceName)
        }
    }
}

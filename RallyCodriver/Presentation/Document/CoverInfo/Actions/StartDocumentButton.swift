// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

// MARK: - View style
struct StartDocumentButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) var isEnabled
    var mainWindowSize: CGSize
    
    func makeBody(configuration: Self.Configuration) -> some View {
        configuration.label
            .frame(maxWidth: .infinity)
            .frame(height: mainWindowSize.proportionalHeight(with: .heightSize),
                   alignment: .center)
            .padding(.horizontal)
            .background(Color.colorGreen.opacity(isEnabled ? 1 : 0.3))
            .cornerRadius(.cornerRadius)
            .opacity(configuration.isPressed ? 0.5 : 1)
    }
}

struct StartDocumentButton: View {
    // MARK: - Private properties
    @Binding private var isLoading: Bool
    private var showResumeButton: Bool
    private var lastShownPage: Int
    private var startAction: () -> Void
    private var resumeAction: () -> Void

    private var titleFont: Font {
        switch fixedWindowSize.principalSize {
            case ...iPadSizes.small.rawValue:
                return .bold18
            case iPadSizes.small.rawValue..<iPadSizes.big.rawValue:
                return .bold22
            case iPadSizes.big.rawValue...:
                return .bold24
            default:
                return .bold22
        }
    }

    // MARK: - Initializers
    init(isLoading: Binding<Bool> = .constant(false),
         showResumeButton: Bool = true,
         lastShownPage: Int = 1,
         startAction: @escaping () -> Void,
         resumeAction: @escaping () -> Void) {
            self._isLoading = isLoading
            self.lastShownPage = lastShownPage
            self.showResumeButton = showResumeButton
            self.startAction = startAction
            self.resumeAction = resumeAction
        }

    // MARK: - View body
    var body: some View {
        HStack {
         
            Button(action: {
                dismissKeyboard()
                startAction()
            }, label: {
                ZStack(alignment: .trailing) {
                    Text(String.actionStartNotes.uppercased())
                        .lineLimit(2)
                        .font(titleFont)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity,
                               maxHeight: .infinity)
                    
                    Image.iconStart
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: fixedWindowSize.proportionalWidth(with: .iconWidth),
                               height: fixedWindowSize.proportionalHeight(with: .iconHeight))
                        .padding(.trailing)
                }
            })
            .buttonStyle(StartDocumentButtonStyle(mainWindowSize: fixedWindowSize))
            
            if (showResumeButton == true) {
                Button(action: {
                    dismissKeyboard()
                    resumeAction()
                }, label: {
                    ZStack(alignment: .trailing) {
                        Text(String(format: .actionRestartNotes.uppercased(), lastShownPage))
                            .lineLimit(2)
                            .font(titleFont)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity,
                                   maxHeight: .infinity)
                        
                        Image.iconStart
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: fixedWindowSize.proportionalWidth(with: .iconWidth),
                                   height: fixedWindowSize.proportionalHeight(with: .iconHeight))
                            .padding(.trailing)
                    }
                })
                .buttonStyle(StartDocumentButtonStyle(mainWindowSize: fixedWindowSize))
            }
        }
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let heightSize: CGFloat = 110
    static let iconWidth: CGFloat = 36
    static let iconHeight: CGFloat = 44
    static let cornerRadius: CGFloat = 8
}

// MARK: - View previews
struct StartDocumentButton_Previews: PreviewProvider {
    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            GeometryReader { geometryProxy in
                VStack(alignment: .center, spacing: 40) {
                    StartDocumentButton(startAction: {
                        print("Start action button pressed!")
                    }, resumeAction: {
                        print("Restart action button pressed!")
                    })

                    StartDocumentButton(startAction: {
                        print("Start action button pressed!")
                    }, resumeAction: {
                        print("Restart action button pressed!")
                    })
                    .disabled(true)
                }
                .padding()
                .background(Color.colorBackgroundGrayLight)
            }
            .previewDevice(PreviewDevice(rawValue: deviceName))
            .previewDisplayName(deviceName)
        }
    }
}

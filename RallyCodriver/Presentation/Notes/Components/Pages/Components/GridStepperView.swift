// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

struct GridStepperView: View {
    // MARK: - View objects
    @Environment(\.popupIsPresented) private var popupIsPresented
    
    // MARK: - Public properties
    @Binding var columns: Int
    
    // MARK: - View body
    var body: some View {
        VStack {
            Spacer()
            
            VStack(spacing: .spacing) {
                Text(String.gridSelection)
                    .font(.bold22)
                    .foregroundColor(.colorTextTabbar)
                    .padding(.top)
                    .padding(.horizontal)
                
                VStack(alignment: .center) {
                    Text(columns.description)
                        .font(.bold22)
                        .foregroundColor(.colorPrimary)
                        .padding(.horizontal)
                    stepper
                }
                .padding(.vertical, .spacing)
                .padding(.horizontal)
                .frame(maxWidth: fixedWindowSize.width / 2)
                .background(Color.colorBackgroundGrayLight)
                
                HStack(spacing: .spacing) {
                    ActionButton(data: .init(title: String.continue)) {
                        popupIsPresented?.wrappedValue = false
                    }
                }
            }
            .padding(.vertical)
            .background(Color.white)
            .cornerRadius(.cornerRadius)
            
            Spacer()
        }
        .padding(.horizontal)
    }
    
    // MARK: - Private views
    private var stepper: some View {
        HStack {
            Button(action: decrement, label: {
                Image(systemName: .iconMinus)
                    .renderingMode(.template)
                    .foregroundStyle(
                        Color.colorPrimary
                            .opacity(columns <= .minColumns ? 0.2 : 1)
                    )
                    .padding()
            })
            .disabled(columns <= .minColumns)

            Divider()
                .frame(maxHeight: .dividerHeight)
            
            Button(action: augment, label: {
                Image(systemName: .iconPlus)
                    .renderingMode(.template)
                    .foregroundStyle(
                        Color.colorPrimary
                            .opacity(columns >= .maxColumns ? 0.2 : 1)
                    )
                    .padding()
            })
            .disabled(columns >= .maxColumns)
        }
        .background(Color.white)
        .clipShape(
            RoundedRectangle(
                cornerSize: CGSize(
                    width: .cornerRadius,
                    height: .cornerRadiusHeight
                )
            )
        )
    }
    
    //MARK: Private functions
    private func decrement() {
        if columns > .minColumns {
            columns -= 1
        }
    }
    
    private func augment() {
        if columns < .maxColumns {
            columns += 1
        }
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let dividerHeight: CGFloat = 20
    static let spacing: CGFloat = 40
    static let cornerRadius: CGFloat = 8
    static let cornerRadiusHeight: CGFloat = 16
}

// MARK: - Private extension String
private extension String {
    static let iconMinus: String = "minus"
    static let iconPlus: String = "plus"
}

// MARK: - Private extension String
private extension Int {
    static let minColumns: Int = 3
    static let maxColumns: Int = 6
}

struct GridStepperView_Previews: PreviewProvider {
    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            GeometryReader { proxy in
                GridStepperView(columns: .constant(4))
            }
            .previewDevice(PreviewDevice(rawValue: deviceName))
            .previewDisplayName(deviceName)
        }
    }
}

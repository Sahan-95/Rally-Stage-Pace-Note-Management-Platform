// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

@MainActor
struct FoldersExplorerView: View {
    // MARK: - View objects
    @Environment(\.popupIsPresented) private var popupIsPresented
    @ObservedObject var state: FoldersExplorerState

    // MARK: - Public properties
    var viewTitle: String
    var actionTitle: String
    var onConfirm: (((any ArchiveProtocol)?) -> Void)?

    // MARK: - View Body
    var body: some View {
        VStack {
            Spacer()

            VStack(spacing: 0) {
                Text(viewTitle)
                .font(.bold22)
                .foregroundColor(.colorTextTabbar)
                .padding(.top)
                .padding(.horizontal)

                Rectangle()
                    .fill(Color.colorBackgroundGrayLight)
                    .frame(maxWidth: .infinity)
                    .frame(height: fixedWindowSize.proportionalHeight(with: .titleDividerHeight))
                    .padding(.top, .padding)

                FoldersView(state: state.stateFolder)
                    .environmentObject(NavigationRouter(navStack: .init()))
                    .frame(maxWidth: .infinity)
                    .frame(height: .componentFoldersHeight)
                    .padding(.vertical, .padding)
                    .padding(.bottom, .padding)

                HStack(spacing: .padding) {
                    ActionButton(data: .init(title: .cancel.uppercased())) {
                        popupIsPresented?.wrappedValue = false
                    }

                    ActionButton(data: .init(title: actionTitle.uppercased())) {
                        onConfirm?(state.selectedArchive)
                        popupIsPresented?.wrappedValue = false
                    }
                    .disabled(!state.isActionConfirmEnable)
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
    static let padding: CGFloat = 20
    static let titleDividerHeight: CGFloat = 20
    static let componentFoldersHeight: CGFloat = 300

}

// MARK: - View Previews
struct FoldersExplorerView_Previews: PreviewProvider {
    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            GeometryReader { geometryProxy in
                VStack {
                    FoldersExplorerView(
                        state: .init(foldersOriginType: .codriver,
                                     foldersExplorerType: .folder),
                        viewTitle: "Move \"File.rc\" to ",
                        actionTitle: "Move")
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

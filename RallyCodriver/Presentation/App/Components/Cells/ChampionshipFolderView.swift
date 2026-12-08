// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

// MARK: - View style
struct ChampionshipFolderViewStyle: ButtonStyle {
    @Environment(\.isEnabled) var isEnabled
    var mainWindowSize: CGSize
    
    func makeBody(configuration: Self.Configuration) -> some View {
        configuration.label
            .frame(maxWidth: .infinity)
            .frame(height: mainWindowSize.proportionalHeight(with: .heightSize),
                   alignment: .leading)
            .background(isEnabled ? Color.white : Color.white)
            .cornerRadius(.cornerRadius)
            .overlay(
                RoundedRectangle(cornerRadius: .cornerRadius)
                    .stroke(Color.colorBackgroundGray, lineWidth: 2)
            )
            .opacity(configuration.isPressed ? 0.5 : 1)
    }
}

struct ChampionshipFolderView: View {
    // MARK: - Public properties
    var folder: FolderData

    // MARK: - View body
    var body: some View {
        ZStack(alignment: .leading) {
            Image.iconChampionshipTrophy
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(height: fixedWindowSize.proportionalHeight(with: .heightSize),
                       alignment: .leading)

            Text(folder.name.uppercased())
                .font(.bold24)
                .foregroundColor(.colorPrimary)
                .lineLimit(2)
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.6)
                .padding(.horizontal, .itemPadding)
                .frame(maxWidth: .infinity,
                       alignment: .center)
        }
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let heightSize: CGFloat = 128
    static let itemPadding: CGFloat = 20
    static let cornerRadius: CGFloat = 8
}

// MARK: - View previews
struct ChampionshipFolderView_Previews: PreviewProvider {
    static let columns: [GridItem] = Array(repeating: .init(.flexible()), count: 4)
    
    static var previews: some View {
        ZStack {
            Color.colorBackgroundGrayLight.ignoresSafeArea(.all)
            ScrollView {
                LazyVGrid(columns: columns, spacing: 16) {
                    ChampionshipFolderView(
                        folder: .init(
                            creationDate: Date(),
                            modificationDate: Date(),
                            name: "CPT CATALUNYA TERRA",
                            url: .init(filePath: "2023/CPT CATALUNYA TERRA"),
                            type: .folder
                        )
                    )
                }
            }
        }
    }
}

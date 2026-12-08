// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

struct PagePreviewView: View {
    // MARK: - Public properties
    @Binding var noteMode: NoteModeType
    @Binding var lineConfiguration: NoteLinesConfiguration
    @Binding var pageNumberAlignment: PageCounterAlignment
    @Binding var pageCounterType: PageCounterType
    @Binding var orientation: SimpleOrientation
    
    // MARK: - View body
    var body: some View {
        GeometryReader { geometryProxy in
            switch orientation {
                case .portrait:
                    portraitView(size: geometryProxy.size)

                case .landscape:
                    landscapeView(size: geometryProxy.size)
            }
        }
    }
    
    // MARK: - private views
    private func portraitView(size: CGSize) -> some View {
        VStack(spacing: 0) {
            headerView(height: fixedWindowSize.proportionalHeight(with: size.height * 0.20))
                .frame(height: fixedWindowSize.proportionalHeight(with: size.height * 0.20))

            ZStack(alignment: pageNumberAlignment.alignment) {
                linesView(for: lineConfiguration,
                          with: calculatePortraitLineHeight(size: size))
                pageIndicator
            }
        }
        .overlay {
            borderBackground
        }
        .cornerRadius(.cornerRadius)
    }

    private func calculatePortraitLineHeight(size: CGSize) -> CGFloat {
        let portraitSize = size.width * UIScreen.main.bounds.size.height / UIScreen.main.bounds.size.width
        let numLines = lineConfiguration.lines
        
        return portraitSize / CGFloat(numLines)
    }
    
    private func landscapeView(size: CGSize) -> some View {
        VStack(spacing: 0) {
            headerView(height: fixedWindowSize.proportionalHeight(with: size.height * 0.20))
                .frame(height: fixedWindowSize.proportionalHeight(with: size.height * 0.20))

            let landscapeLineConfiguration: NoteLinesConfiguration =
                .init(lines: calculateLandscapeNumLines(size: size),
                      lineWidth: lineConfiguration.lineWidth,
                      lineColor: lineConfiguration.lineColor,
                      selectedLine: lineConfiguration.selectedLine,
                      selectedColor: lineConfiguration.selectedColor,
                      pageBackgroundColor: lineConfiguration.pageBackgroundColor,
                      isGridActive: lineConfiguration.isGridActive,
                      gridColor: lineConfiguration.gridColor,
                      gridWidth: lineConfiguration.gridWidth)
            let landscapeLineHeight = calculateLandscapeLineHeight(size: size)

            linesView(for: landscapeLineConfiguration,
                      with: landscapeLineHeight)
        }
        .overlay {
            borderBackground
        }
        .cornerRadius(.cornerRadius)
    }

    private func calculateLandscapeNumLines(size: CGSize) -> Int {
        let portraitLineHeight = calculatePortraitLineHeight(size: size)
        let landscapeSize = size.width * (UIScreen.main.bounds.size.width*0.9) / UIScreen.main.bounds.size.height
        
        print("######## Num lines: ", (landscapeSize/portraitLineHeight))
        
        return Int(round(landscapeSize/portraitLineHeight))
    }

    private func calculateLandscapeLineHeight(size: CGSize) -> CGFloat {
        // defaultScreenHeight -> defaultScreenWidth
        // size.width -> X
        //
        // X = size.width * size.defaultScreenWidth / size.defaultScreenHeight
        //
        let landscapeSize = size.width * UIScreen.main.bounds.size.width / UIScreen.main.bounds.size.height
        let numLines = calculateLandscapeNumLines(size: size)
        
        return landscapeSize / CGFloat(numLines)
    }
    
    private func headerView(height: CGFloat) -> some View {
        ZStack(alignment: .topLeading) {
            VStack {
                Image.imageLogoColor
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(maxHeight: height * 0.5)
            }
            .padding(.leading)
            .frame(maxHeight: .infinity,
                   alignment: .center)

            VStack(spacing: 0) {
                Rectangle()
                    .frame(height: fixedWindowSize.proportionalHeight(with: 4))
                    .foregroundColor(noteMode.color)
                
                HStack(alignment: .center) {
                    Spacer()
                    headerNoteModeView
                    Spacer()
                }
            }
        }
        .background(Color.grayMediumDark)
        .zIndex(1)
    }

    private var headerNoteModeView: some View {
        VStack(alignment: .center) {
            Text(noteMode.title)
                .font(.bold40)
                .foregroundColor(.white)
        }
        .padding(.horizontal)
        .frame(maxHeight: .infinity)
        .background(noteMode.color)
        .cornerRadius(4, corners: [.bottomLeft, .bottomRight])
        .shadow(color: .colorShadow, radius: 4, x: 0, y: 5)
    }
    
    private func linesView(for lineConfiguration: NoteLinesConfiguration,
                           with lineHeight: CGFloat) -> some View {
        LinesView(
            lineHeigth: lineHeight,
            lineConfiguration: lineConfiguration
        )
    }
    
    private var pageIndicator: some View {
        Text(pageCounterType == .backward ? String.regressive : String.regular)
            .font(.bold22)
            .foregroundColor(.colorTextPrimary)
            .padding()
    }
    
    private var borderBackground: some View {
        RoundedRectangle(cornerRadius: .cornerRadius)
            .stroke(Color.grayDark,
                    lineWidth: .overlayLineWidth)
    }
}

// MARK: - Private extension
private extension CGFloat {
    static let cornerRadius: CGFloat = 8
    static let overlayLineWidth: CGFloat = 2
}

private extension String {
    static let regressive: String = "10/10"
    static let regular: String = "1/10"
}

struct PagePreviewView_Previews: PreviewProvider {
    @State static private var lineConfigurationR =
    NoteLinesConfiguration(
        lines: 5,
        lineWidth: 2,
        lineColor: Color.grayMedium.opacity(0.5),
        selectedLine: 4,
        selectedColor: Color.grayDark
    )

    @State static private var lineConfigurationN =
        NoteLinesConfiguration(
            lines: 5,
            lineWidth: 2,
            lineColor: Color.grayMedium
        )

    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            HStack {
                PagePreviewView(
                    noteMode: .constant(.R),
                    lineConfiguration: $lineConfigurationR,
                    pageNumberAlignment: .constant(.bottomTrailing),
                    pageCounterType: .constant(.foward),
                    orientation: .constant(.portrait)
                )
                .frame(height: 515)
                
                PagePreviewView(
                    noteMode: .constant(.N),
                    lineConfiguration: $lineConfigurationN,
                    pageNumberAlignment: .constant(.bottomTrailing),
                    pageCounterType: .constant(.backward),
                    orientation: .constant(.landscape)
                )
                .frame(height: 515)
            }
            .frame(maxHeight: .infinity)
            .background(Color.colorBackgroundLightest)
            .previewDevice(PreviewDevice(rawValue: deviceName))
            .previewDisplayName(deviceName)
        }
    }
}

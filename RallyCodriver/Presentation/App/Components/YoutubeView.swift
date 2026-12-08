// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI
import YouTubePlayerKit

struct YoutubeView: View {
    @Environment(\.presentationMode) var presentationMode
    
    @ObservedObject var reloadViewHelper = ReloadViewHelper()
    
    // MARK: Public Properties
    var webCodriverTutorial: String = Constants.webCodriverTutorialEN
    
    // MARK: Private Properties
    private var youTubePlayer: YouTubePlayer
    
    // MARK: - Initializers
    init(webCodriverTutorial: String)
    {
        self.webCodriverTutorial = webCodriverTutorial
        
        self.youTubePlayer = YouTubePlayer(
            source: .url(webCodriverTutorial),
            configuration: .init(
                //autoPlay: true,
                //showControls: false,
                loopEnabled: true
            )
        )
    }
    
    // MARK: - View body
    var body: some View {
        VStack {
            ZStack(alignment: .trailing) {
                HStack {
                    ActionButton(
                        data: .init(
                            icon: Image(systemName: .reloadIcon)
                        ),
                        action: {
                            reloadViewHelper.reloadView()
                        }
                    )
                    .padding(.horizontal, .iconPadding)
                    Spacer()
                    ActionButton(
                        data: .init(
                            title: String.tutorialYoutubeActionButton
                        ),
                        action: {
                            openUserManual()
                        }
                    )
                    .frame(maxWidth: .infinity,
                           alignment: .center)
                    .padding(.horizontal)
                    Spacer()
                    Button {
                        presentationMode.wrappedValue.dismiss()
                    } label: {
                        Image.iconClose
                            .resizable()
                            .scaledToFit()
                            .frame(width: .iconCloseSize,
                                   height: .iconCloseSize,
                                   alignment: .center)
                    }
                    .padding(.horizontal, .iconPadding)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical)
            
            YouTubePlayerView(self.youTubePlayer) { state in
                // Overlay ViewBuilder closure to place an overlay View
                // for the current `YouTubePlayer.State`
                switch state {
                case .idle:
                    ProgressView()
                case .ready:
                    EmptyView()
                case .error(let error):
                    Text(verbatim: "YouTube player couldn't be loaded")
                }
            }
        }
    }
}

private func openUserManual() {
    if let url = URL(string: "\(Constants.webCodriverAppManual)"), UIApplication.shared.canOpenURL(url) {
        UIApplication.shared.open(url)
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let iconPadding: CGFloat = 12
    static let iconCloseSize: CGFloat = 40
}

// MARK: - Private extension String
private extension String {
    static var reloadIcon: String = "goforward"
}

struct YoutubeView_Previews: PreviewProvider {
    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            GeometryReader { proxy in
                YoutubeView(webCodriverTutorial: Constants.webCodriverTutorialEN)
            }
            .previewDevice(PreviewDevice(rawValue: deviceName))
            .previewDisplayName(deviceName)
        }
    }
}

class ReloadViewHelper: ObservableObject {
    func reloadView() {
        objectWillChange.send()
    }
}

// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

struct MessageBannerView: ViewModifier {
    struct BannerData {
        var title:String
        var detail:String
        var type: BannerType
        var position: Edge = .bottom
    }

    enum BannerType {
        case info
        case warning
        case success
        case error

        var tintColor: Color {
            switch self {
                case .info: return Color.colorPrimary
                case .success: return Color.colorGreen
                case .warning: return Color.yellow
                case .error: return Color.colorRed
            }
        }
        
        var textColor: Color {
            switch self {
                case .info: return Color.white
                case .success: return Color.white
                case .warning: return Color.black
                case .error: return Color.black
            }
        }

        var timeToShow: DispatchTime {
            switch self {
                case .info: return .now() + 6
                case .success: return .now() + 4
                case .warning: return .now() + 6
                case .error: return .now() + 6
            }
        }
    }

    @Binding var show: Bool
    var data: BannerData?

    func body(content: Content) -> some View {
        ZStack {
            content
            if let data, show {
                GeometryReader { geometryProxy in
                    VStack(alignment: .center) {
                        if data.position == .bottom {
                            Spacer()
                        }

                        VStack(alignment: .center,
                               spacing: 8) {
                            Text(data.title)
                                .font(.bold20)
                                .lineLimit(1)
                                .multilineTextAlignment(.center)
                            Text(data.detail)
                                .font(.regular18)
                                .multilineTextAlignment(.center)
                        }
                        .padding(12)
                        .frame(maxWidth: geometryProxy.size.width / 2,
                               alignment: .center)
                        .foregroundColor(data.type.textColor)
                        .background(data.type.tintColor)
                        .cornerRadius(8)

                        if data.position == .top {
                            Spacer()
                        }
                    }
                    .padding()
                    .frame(maxWidth: .infinity,
                           alignment: .center)
                    .animation(.easeInOut, value: show)
                    .transition(
                        AnyTransition.move(edge: data.position)
                            .combined(with: .opacity)
                    )
                    .onTapGesture {
                        withAnimation {
                            self.show = false
                        }
                    }
                    .onAppear(perform: {
                        DispatchQueue.main.asyncAfter(deadline: data.type.timeToShow) {
                            withAnimation {
                                self.show = false
                            }
                        }
                    })
                }
            }
        }
    }
}

extension View {
    func messageBanner(show: Binding<Bool>,
                       data: MessageBannerView.BannerData?) -> some View {
        self.modifier(
            MessageBannerView(show: show,
                              data: data)
        )
    }
}

struct MessageBannerView_Previews: PreviewProvider {
    @State static var showBanner: Bool = true

    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            VStack {
                Text("Hello")
            }
            .messageBanner(
                show: $showBanner,
                data: MessageBannerView.BannerData(
                    title: "GPS NOT AUTHORIZED",
                    detail: "Needs GPS permissions for this functionallity. Go to iPad settings and activate GPS permissions for Rally Codriver app",
                    type: .info
                )
            )
            .messageBanner(
                show: $showBanner,
                data: MessageBannerView.BannerData(
                    title: "GPS NOT AUTHORIZED",
                    detail: "Needs GPS permissions for this functionallity. Go to iPad settings and activate GPS permissions for Rally Codriver app",
                    type: .error,
                    position: .top
                )
            )
            .previewDevice(PreviewDevice(rawValue: deviceName))
            .previewDisplayName(deviceName)
        }
    }
}

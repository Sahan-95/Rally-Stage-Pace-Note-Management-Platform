// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI
import StoreKit
//import FirebaseAnalytics

struct SubscriptionsView: View {
    @Environment(\.presentationMode) var presentationMode
    
    // MARK: - View objects
    @EnvironmentObject private var navigationRouter: NavigationRouter
    @ObservedObject var state: SubscriptionsState

    // MARK: - Private properties
    private let errorPurchaseSuscriptionData = MessageBannerView.BannerData(
        title: .alertTitle,
        detail: .msgPurchaseSubscriptionError,
        type: .error
    )
    
    private var titleFont: Font {
        switch fixedWindowSize.principalSize {
            case ...iPadSizes.small.rawValue:
                return .bold18
            case iPadSizes.small.rawValue..<iPadSizes.big.rawValue:
                return .bold20
            case iPadSizes.big.rawValue...:
                return .bold24
            default:
                return .bold20
        }
    }
    
    private var featuresFont: Font {
        switch fixedWindowSize.principalSize {
            case ...iPadSizes.small.rawValue:
                return .light12
            case iPadSizes.small.rawValue..<iPadSizes.big.rawValue:
                return .light14
            case iPadSizes.big.rawValue...:
                return .light16
            default:
                return .light14
        }
    }
    
    private var featuresTitleFont: Font {
        switch fixedWindowSize.principalSize {
            case ...iPadSizes.small.rawValue:
                return .bold14
            case iPadSizes.small.rawValue..<iPadSizes.big.rawValue:
                return .bold16
            case iPadSizes.big.rawValue...:
                return .bold20
            default:
                return .bold16
        }
    }
    
    // MARK: - Initializers
    init(state: SubscriptionsState) {
        self.state = state
    }

    // MARK: - View body
    var body: some View {
        SubscriptionStoreView(groupID: Constants.skSubscriptionGrouptId) {
            paywallView
        }
        .accentColor(.colorPrimary)
        .backgroundStyle(.clear)
        .subscriptionStoreControlStyle(.buttons)
        
        .storeButton(.visible, for: .restorePurchases, .redeemCode, .policies)
        //.storeButton(.hidden, for: .cancellation, .policies)
        .subscriptionStorePolicyDestination(url: URL(string: "\(Constants.webCodriverAppPrivacy)")!, for: .privacyPolicy)
        .subscriptionStorePolicyDestination(url: URL(string: "\(Constants.webCodriverAppLegalTermns)")!, for: .termsOfService)
        .onInAppPurchaseStart { product in
            print(product.displayName)
        }
        .onInAppPurchaseCompletion { product, result in
            if case .success(.success(let transaction)) = result {
                
               // Analytics.logEvent(AnalyticsEventPurchase,
                                //   parameters: [AnalyticsParameterItemID: product.id])
                
                print("Purchased successfully: \(transaction.signedDate)")
                presentationMode.wrappedValue.dismiss()
            } else if case .success(.userCancelled) = result {
                print("User Cancelled")
            }
            else {
                print("Something else happened")
                state.showPurchaseSuscriptionAlert.toggle()
            }
        }
        .messageBanner(
            show: $state.showPurchaseSuscriptionAlert,
            data: errorPurchaseSuscriptionData
        )
       // .analyticsScreen(
         //   name: "Subscriptions",
          //  extraParameters: [
            //    AnalyticsParameterScreenName: "\(type(of: self))",
              //  AnalyticsParameterScreenClass: "\(type(of: self))"
          //  ]
       // )
    }
    
    // MARK: - Private views
    private var paywallView: some View {
        VStack(alignment: .leading) {
            VStack {
                ZStack {
                    Image.imageSuscriptionHeaderBackground
                        .resizable()
                        .scaledToFit()
                        .frame(height: 180)
                    
                    HStack(alignment: .center, spacing: 20) {
                        Image.imageLogoWhite
                            .resizable()
                            .scaledToFit()
                            .frame(height: .logoHeight)
                        
                        Spacer()
                        
                        Text(String.subscriptionTitle)
                            .font(titleFont)
                            .foregroundColor(.white)
                    }
                    .padding(.horizontal, .paddingMedium*4)
                }
                
                Spacer()

                Features()
            }
            .frame(maxWidth: .infinity, alignment: .center)
            .background(Color.white)
        }
        .foregroundStyle(.white)
        .containerBackground(.white, for: .subscriptionStoreFullHeight)
        .frame(maxHeight: .infinity)
    }
    
    private func Features() -> some View {
        
        ScrollView(.vertical, showsIndicators: false) {
            LazyVGrid(columns: createColumns(), spacing: 2) {
                pageItemsView()
            }
            .padding([.top, .horizontal], .paddingMedium)
        }
        .scrollBounceBehavior(.basedOnSize)
    }
    
    private func createColumns() -> [GridItem] {
        var gridItems = [GridItem]()
        for _ in 0..<1 {
            gridItems.append(
                GridItem(.flexible(),
                         spacing: 8)
            )
        }
        
        return gridItems
    }
    
    private func pageItemsView() -> some View {
        VStack {
            Text(String.subscriptionFeatureTitle)
                .font(featuresTitleFont)
                .foregroundColor(.colorTextPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal)
            
            ForEach(Constants.subscriptionFeatures.indices, id: \.self) { index in
                let feature = Constants.subscriptionFeatures[index]
                
                GeometryReader { geometry in
                    VStack {
                        HStack(alignment: .center, spacing: 20) {
                            Text(feature.description)
                                .font(featuresFont)
                                .foregroundColor(.colorTextPrimary)
                            //.fixedSize(horizontal: false, vertical: true)
                                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
                            //.frame(maxWidth: geometry.size.width*0.8)
                            //.background(Color.blue)
                            
                            if feature.includedInNoActiva {
                                Image.iconCheckYES
                                    .resizable()
                                    .scaledToFit()
                                    .frame(height: .checkHeight)
                            }
                            else {
                                Image.iconCheckNO
                                    .resizable()
                                    .scaledToFit()
                                    .frame(height: .checkHeight)
                            }
                            
                            if feature.includedInActiva {
                                Image.iconCheckYES
                                    .resizable()
                                    .scaledToFit()
                                    .frame(height: .checkHeight)
                            }
                            else {
                                Image.iconCheckNO
                                    .resizable()
                                    .scaledToFit()
                                    .frame(height: .checkHeight)
                            }
                        }
                        .padding(.horizontal)
                        
                        if index < (Constants.subscriptionFeatures.count-1) {
                            Rectangle()
                                .fill(Color.colorShadow)
                                .frame(width: geometry.size.width*0.95, height: 1)
                                .padding(.horizontal)
                        }
                    }
                }
            }
            .frame(height: .cellHeight)
            //.background(Color.blue)
        }
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let logoHeight: CGFloat = 80
    static let checkHeight: CGFloat = 20
    static let cellHeight: CGFloat = 50
    static let titlePadding: CGFloat = 16
    static let featuresPadding: CGFloat = 4
    static let paddingMedium: CGFloat = 16
}

// MARK: - View previews
struct SubscriptionsView_Previews: PreviewProvider {
    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            GeometryReader { geometryProxy in
                VStack(alignment: .leading) {
                    SubscriptionsView(state: suscriptionState)
                    Spacer()
                }
                .frame(maxWidth: .infinity,
                       maxHeight: .infinity,
                       alignment: .top)
            }
            .previewDevice(PreviewDevice(rawValue: deviceName))
            .previewDisplayName(deviceName)
        }
    }
}

// Copyright ©2023 Rally Innovation. All rights reserved.

import SwiftUI
import NavigationStack

struct CodriverProfileView: View {
    // MARK: - View objects
    @EnvironmentObject private var navigationRouter: NavigationRouter
    @ObservedObject var state: SettingsTemplateState
    
    // MARK: - Body View
    var body: some View {
        VStack(spacing: 30) {
            SettingsTemplateHeaderView(state: state)
            Text(/*@START_MENU_TOKEN@*/"Hello, World!"/*@END_MENU_TOKEN@*/)
        }
    }
}

struct CodriverProfileView_Previews: PreviewProvider {
    static var previews: some View {
        CodriverProfileView(state: SettingsTemplateState())
    }
}

// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

class RatingViewData: ObservableObject {
    @Published var key: String
    @Published var value: String
    var isDefault: Bool

    init(key: String, value: String, isDefault: Bool = false) {
        self.key = key
        self.value = value
        self.isDefault = isDefault
    }
}

struct RatingsView: View {
    var ratings: [RatingViewData]
    @Binding var isEditing: Bool

    var body: some View {
        VStack {
            List(0..<ratings.count, id: \.self) { rowIndex in
                if let rating = ratings[safe: rowIndex] {
                    RatingView(
                        rating: rating,
                        isEditing: $isEditing,
                        rowIndex: rowIndex
                    )
                }
            }
            .scrollIndicators(.hidden)
            .environment(\.defaultMinListRowHeight,
                          fixedWindowSize.proportionalHeight(with: 50))
            .listStyle(PlainListStyle())
        }
    }
}

struct RatingsView_Previews: PreviewProvider {
    static var previews: some View {
        RatingsView(
            ratings: stageInfoRatings,
            isEditing: .constant(true)
        )
    }
}

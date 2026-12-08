// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

struct ModeSelectorView: View {
    // MARK: - Public properties
    var notesModeSelected: Binding<NoteModeType>

    private let options: [ModeSegmentedButtons.Option] = [
        .init(title: NoteModeType.N.title,
              data: NoteModeType.N,
              isEnabled: true,
              selectedColor: NoteModeType.N.color),
        .init(title: NoteModeType.R.title,
              data: NoteModeType.R,
              isEnabled: true,
              selectedColor: NoteModeType.R.color)
    ]
    
    var body: some View {
        ModeSegmentedButtons(selectedOption: notesModeSelected,
                             data: options)
    }
}

struct ModeSelectorView_Previews: PreviewProvider {
    @State static private var selected: Binding<NoteModeType> = .constant(.N)

    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            VStack {
                ModeSelectorView(notesModeSelected: selected)
                    .frame(height: 104)
                Spacer()
            }
            .previewDevice(PreviewDevice(rawValue: deviceName))
            .previewDisplayName(deviceName)
        }
    }
}

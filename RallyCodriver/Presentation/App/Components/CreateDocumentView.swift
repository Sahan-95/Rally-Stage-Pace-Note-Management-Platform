// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

private class SettingDocument: Hashable {
    var id: UUID = UUID()
    var name: String = ""

    convenience init(id: UUID = UUID(), name: String = "") {
        self.init()
        self.id = id
        self.name = name
    }

    static func == (lhs: SettingDocument, rhs: SettingDocument) -> Bool {
        lhs.id == rhs.id && lhs.name == rhs.name
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
        hasher.combine(name)
    }
}

struct CreateDocumentView: View {
    // MARK: - View objects
    @Environment(\.popupIsPresented) private var popupIsPresented

    // MARK: - Private properties
    @State private var selectedSetting: SettingDocument
    private var settings: [SettingsData]
    private var onConfirmCreate: ((SettingsData?) -> Void)?

    private var dropdownValues: [SettingDocument] {
        settings.compactMap {
            .init(id: $0.id,
                  name: $0.name)
        }
    }

    // MARK: - Initializers
    init(settings: [SettingsData],
         onConfirmCreate: ((SettingsData?) -> Void)? = nil) {
        self.settings = settings
        self.onConfirmCreate = onConfirmCreate
        self._selectedSetting = State(
            initialValue: .init(id: settings.first?.id ?? UUID(),
                                name: settings.first?.name ?? "")
        )
    }

    // MARK: - View Body
    var body: some View {
        VStack {
            Spacer()
            
            VStack(spacing: .padding) {
                Text(String.documentsCreateFileTitle.uppercased())
                    .font(.bold22)
                    .foregroundColor(.colorTextTabbar)
                    .padding(.top)
                    .padding(.horizontal)
                
                Picker("", selection: $selectedSetting) {
                    ForEach(dropdownValues, id: \.self) { setting in
                        let isSelected = selectedSetting == setting
                        Text(String(setting.name))
                            .font(isSelected ? .bold28 : .bold24)
                            .foregroundColor(isSelected ? .colorPrimary : .colorTextTabbar)
                    }
                }
                .pickerStyle(WheelPickerStyle())
                .labelsHidden()
                .background(Color.grayLightest)
                .frame(maxWidth: .infinity)
                .padding(.horizontal, .padding * 2)
                .cornerRadius(4)
                .shadow(color: Color.colorShadow, radius: 4)
                .zIndex(1)

                HStack(spacing: .padding) {
                    ActionButton(data: .init(title: .cancel.uppercased())) {
                        popupIsPresented?.wrappedValue = false
                    }
                    
                    ActionButton(data:
                            .init(title: .create.uppercased())
                    ) {
                        if let selectedSetting = settingData(from: selectedSetting) {
                            onConfirmCreate?(selectedSetting)
                        }
                        popupIsPresented?.wrappedValue = false
                    }
                    .disabled(selectedSetting.name.isEmpty)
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

    private func settingData(from setting: SettingDocument) -> SettingsData? {
        settings.first { $0.id == setting.id && $0.name == setting.name }
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let cornerRadius: CGFloat = 8
    static let padding: CGFloat = 40
}

// MARK: - View Previews
struct CreateDocumentView_Previews: PreviewProvider {
    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            GeometryReader { geometryProxy in
                VStack {
                    CreateDocumentView(settings: [settingsData,
                                                  settingsData,
                                                  settingsData,
                                                  settingsData,
                                                  settingsData,
                                                  settingsData,
                                                  settingsData,
                                                  settingsData])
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


// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

struct SettingsPreviewView: View {
    // MARK: - View objects
    @ObservedObject var state: SettingsState

    // MARK: Private Properties
    private var lineConfiguration: Binding<NoteLinesConfiguration> {
        .init {
            switch state.notesModeSelected {
                case .N: return map(pageSettings: state.notesSettingsModeN.pageSettings)
                case .R: return map(pageSettings: state.notesSettingsModeR.pageSettings)
                case .P: return map(pageSettings: state.notesSettingsModeP.pageSettings)
            }
        } set: {
            switch state.notesModeSelected {
                case .N: state.notesSettingsModeN.pageSettings = map(linesConfiguration: $0)
                case .R: state.notesSettingsModeR.pageSettings = map(linesConfiguration: $0)
                case .P: state.notesSettingsModeP.pageSettings = map(linesConfiguration: $0)
            }
        }
    }

    private func map(pageSettings: PageSettings) -> NoteLinesConfiguration {
        .init(lines: state.pageLines,
              lineWidth: pageSettings.lineWidth,
              lineColor: pageSettings.lineColor,
              selectedLine: pageSettings.readingLine < 0 ? nil : pageSettings.readingLine,
              selectedColor: pageSettings.readingLineColor,
              pageBackgroundColor: pageSettings.backgroundColor,
              isGridActive: pageSettings.isGridActive,
              gridColor: pageSettings.gridColor,
              gridWidth: pageSettings.gridWidth)
    }

    private func map(linesConfiguration: NoteLinesConfiguration) -> PageSettings {
        .init(backgroundColor: linesConfiguration.pageBackgroundColor,
              lineWidth: linesConfiguration.lineWidth,
              lineColor: linesConfiguration.lineColor,
              isReadingLineActive: linesConfiguration.selectedLine != nil,
              readingLine: linesConfiguration.selectedLine ?? -1,
              readingLineColor: linesConfiguration.selectedColor,
              isGridActive: linesConfiguration.isGridActive,
              gridColor: linesConfiguration.gridColor,
              gridWidth: linesConfiguration.gridWidth)
    }

    private var noteSettings: Binding<NoteSettings> {
        .init {
            switch state.notesModeSelected {
                case .N: return state.notesSettingsModeN
                case .R: return state.notesSettingsModeR
                case .P: return state.notesSettingsModeP
            }
        } set: {
            switch state.notesModeSelected {
                case .N: state.notesSettingsModeN = $0
                case .R: state.notesSettingsModeR = $0
                case .P: state.notesSettingsModeP = $0
            }
        }
    }

    private var previewAspectRatio: CGFloat {
        0.75
    }

    // MARK: - View body
    var body: some View {
        VStack(spacing: .verticalSpace) {
            Text(String.preview.uppercased())
                .font(.bold14)
                .foregroundColor(.colorTextPrimary)
                .padding(.top)

            PagePreviewView(
                noteMode: $state.notesModeSelected,
                lineConfiguration: lineConfiguration,
                pageNumberAlignment: noteSettings.pageNumberAlignment,
                pageCounterType: noteSettings.pageCounterType,
                orientation: noteSettings.orientation
            )
            .aspectRatio(previewAspectRatio,
                         contentMode: .fit)
            .padding(.horizontal)
            .padding(.vertical)
            .frame(maxWidth: .infinity,
                   alignment: .top)
        }
        .frame(maxWidth: .infinity,
               maxHeight: .infinity,
               alignment: .top)
        .background(Color.colorTextPrimary.opacity(0.1))
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let verticalSpace: CGFloat = 40
}

// MARK: - Previews
struct SettingsPreviewView_Previews: PreviewProvider {
    static private var landscapeState: SettingsState {
        let state: SettingsState = .init(settingsType: .fromGlobal)
        state.notesModeSelected = .R
        state.notesSettingsModeR.orientation = .landscape

        return state
    }

    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            GeometryReader { geometryProxy in
                HStack {
                    VStack(spacing: 0) {
                        VStack(spacing: 0) {
                            SettingsPreviewView(state: .init(settingsType: .fromGlobal))
                        }
                        .background(Color.white)
                        .cornerRadius(16)
                        .padding(.vertical)
                        .padding(.horizontal, 40)
                        .shadow(color: .colorShadow, radius: 4)
                    }
                    .frame(maxWidth: geometryProxy.size.width / 2,
                           maxHeight: .infinity)
                    .background(Color.colorBackgroundLightest)

                    VStack(spacing: 0) {
                        VStack(spacing: 0) {
                            SettingsPreviewView(state: landscapeState)
                        }
                        .background(Color.white)
                        .cornerRadius(16)
                        .padding(.vertical)
                        .padding(.horizontal, 40)
                        .shadow(color: .colorShadow, radius: 4)
                    }
                    .frame(maxWidth: geometryProxy.size.width / 2,
                           maxHeight: .infinity)
                    .background(Color.colorBackgroundLightest)
                }
            }
            .previewDevice(PreviewDevice(rawValue: deviceName))
            .previewDisplayName(deviceName)
        }
    }
}

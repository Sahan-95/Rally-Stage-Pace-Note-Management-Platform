// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI
import NavigationStack
import PencilKit

struct SettingsConfigurationView: View {
    // MARK: - View objects
    @EnvironmentObject private var navigationRouter: NavigationRouter
    @ObservedObject var state: SettingsState
    
    // MARK: Private Properties
    @State private var text: String = ""
    @State private var backgroundSelectedColor: Color = .white
    @State private var lineSelectedColor: Color = .grayMedium
    @State private var readingLineSelectedColor: Color = .grayLightest
    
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
            
            state.onNotesSettingsUpdated()
        }
    }
    
    private var toolsSettings: Binding<[CanvasTool]> {
        .init {
            switch state.notesModeSelected {
                case .N: return state.notesSettingsModeN.toolsSettings.compactMap{ $0 as? CanvasTool }
                case .R: return state.notesSettingsModeR.toolsSettings.compactMap{ $0 as? CanvasTool }
                case .P: return state.notesSettingsModeP.toolsSettings.compactMap{ $0 as? CanvasTool }
            }
        } set: {
            switch state.notesModeSelected {
                case .N: state.notesSettingsModeN.toolsSettings = $0
                case .R: state.notesSettingsModeR.toolsSettings = $0
                case .P: state.notesSettingsModeP.toolsSettings = $0
            }
            
            state.onNotesSettingsUpdated()
        }
    }
    
    private var titleFont: Font {
        .bold14
    }
    
    private var pageLines: Binding<SettingsOptionDropdownView<Int>.Option> {
        .init {
            .init(title: "\(state.pageLines)",
                  data: state.pageLines)
        } set: {
            state.pageLines = $0.data
        }
    }
    
    private var readingLine: Binding<SettingsOptionDropdownView<Int>.Option> {
        .init {
            .init(title: "\(noteSettings.pageSettings.readingLine.wrappedValue)",
                  data: noteSettings.pageSettings.readingLine.wrappedValue)
        } set: {
            noteSettings.pageSettings.readingLine.wrappedValue = $0.data
        }
    }
    
    private var pageNumberAlignment: Binding<SettingsOptionDropdownView<PageCounterAlignment>.Option> {
        .init {
            .init(title: "\(noteSettings.pageNumberAlignment.wrappedValue.alignment.description)",
                  data: noteSettings.pageNumberAlignment.wrappedValue)
        } set: {
            noteSettings.pageNumberAlignment.wrappedValue = $0.data
        }
    }
    
    
    // MARK: - View body
    var body: some View {
        ZStack {
            ScrollView(.vertical, showsIndicators: false) {
                VStack(alignment: .leading, spacing: .verticalSpace) {
                    distanceUnitsSettings
                    pageSettings
                    backgroundSettings
                    linesSettings
                        .zIndex(3)
                    
                    if state.isReadingLineSettingsAvailable {
                        readingLineSettings
                            .zIndex(2)
                    }
                    
                    pageNumerationSettings
                        .zIndex(1)
                    
                    toolsConfigurators(tools: toolsSettings)
                }
                .padding(.horizontal)
                .padding(.top, .verticalSpace)
                .padding(.bottom, .verticalSpace * 2)
                .frame(maxWidth: .infinity,
                       alignment: .topLeading)
            }
            .frame(maxHeight: .infinity)
            .scrollBounceBehavior(.basedOnSize)
        }
    }
    
    // MARK: - Private views
    private var distanceUnitsSettings: some View {
        SettingsSelectorView(
            title: .distanceUnits,
            selectedOption: $state.distanceUnits,
            options: [
                .init(title: .kms,
                      data: DistanceUnitType.km),
                .init(title: .miles,
                      data: DistanceUnitType.mile)
            ]
        )
    }
    
    private var pageSettings: some View {
        VStack(alignment: .leading, spacing: .verticalSpace) {
            separatorView
            
            SettingsSelectorView(
                title: .orientation,
                selectedOption: noteSettings.orientation,
                options: [
                    .init(title: .portrait,
                          data: SimpleOrientation.portrait),
                    .init(title: .landscape,
                          data: SimpleOrientation.landscape,
                          isEnabled: !state.isDocumentWithImages())
                ]
            )
            
            SettingsSelectorView(
                title: .passPages,
                selectedOption: noteSettings.scrollType,
                options: [
                    .init(title: .fullPage,
                          data: .fullPage,
                          isEnabled: state.isEnabledScrollType(.fullPage)),
                    .init(title: .roll,
                          data: .roll,
                          isEnabled: state.isEnabledScrollType(.roll))
                ]
            )
        }
    }
    
    private var backgroundSettings: some View {
        VStack(alignment: .leading, spacing: .verticalSpace) {
            separatorView
            titleView(
                .backgroundColor,
                with: noteSettings.pageSettings.backgroundColor
            )
        }
    }
    
    private var linesSettings: some View {
        VStack(alignment: .leading, spacing: 0) {
            separatorView
                .padding(.bottom, .verticalSpace)
            
            titleView(
                .lines,
                with: noteSettings.pageSettings.lineColor
            )
            .padding(.bottom, (.verticalSpace / 2))
            
            HStack {
                SettingsOptionPickerButton(
                    selectedValue: pageLines,
                    values: state.lineValues,
                    isDropdownEnabled: true
                )
                .frame(width: .componentDropdownNumbers)
                .onChange(of: state.pageLines) { _ in
                    state.onNotesSettingsUpdated()
                }
                .zIndex(2)
                
                Spacer()
                
                SlidersIntensityWidthView(
                    sliderType: .width,
                    lineWidth: noteSettings.pageSettings.lineWidth
                )
            }
            .frame(maxWidth: .infinity)
        }
    }
    
    private var readingLineSettings: some View {
        VStack(alignment: .leading, spacing: 0) {
            separatorView
                .padding(.bottom, .verticalSpace)
            
            titleView(
                .readingLine,
                with: noteSettings.pageSettings.readingLineColor,
                canActivate: true,
                isActive: noteSettings.pageSettings.isReadingLineActive
            )
            .padding(.bottom, (.verticalSpace / 2))
            
            if noteSettings.pageSettings.isReadingLineActive.wrappedValue {
                HStack {
                    SettingsOptionPickerButton(
                        selectedValue: readingLine,
                        values: state.readingLineValues,
                        isDropdownEnabled: true
                    )
                    .frame(width: .componentDropdownNumbers)
                    .zIndex(2)
                    
                    Spacer()
                }
                .frame(maxWidth: .infinity)
                .zIndex(1)
            }
        }
    }
    
    private var gridSettings: some View {
        VStack(alignment: .leading, spacing: 0) {
            separatorView
                .padding(.bottom, .verticalSpace)
            
            titleView(.grid,
                      with: noteSettings.pageSettings.gridColor,
                      canActivate: true,
                      isActive: noteSettings.pageSettings.isGridActive)
            
            if noteSettings.pageSettings.isGridActive.wrappedValue {
                SlidersIntensityWidthView(
                    sliderType: .width,
                    lineWidth: noteSettings.pageSettings.gridWidth
                )
                .padding(.top, (.verticalSpace / 2))
            }
        }
    }
    
    private var pageNumerationSettings: some View {
        VStack(alignment: .leading, spacing: .verticalSpace) {
            separatorView
            
            HStack(alignment: .center, spacing: 0) {
                Text(String.pages)
                    .font(titleFont)
                    .foregroundColor(.colorTextPrimary)
                
                Spacer()
                
                SettingsOptionPickerButton(
                    selectedValue: pageNumberAlignment,
                    values: state.alignmentValues,
                    isDropdownEnabled: true
                )
                .frame(width: fixedWindowSize.proportionalWidth(with: .componentOptionSelector))
                .frame(alignment: .trailing)
            }
            .zIndex(1)
            
            pageCounterSettings
        }
    }
    
    private var pageCounterSettings: some View {
        VStack(alignment: .leading, spacing: .verticalSpace) {
            SettingsSelectorView(title: .counter,
                                 selectedOption: noteSettings.pageCounterType,
                                 options: [.init(title: .foward,
                                                 data: PageCounterType.foward),
                                           .init(title: .backward,
                                                 data: PageCounterType.backward)])
        }
    }
    
    private var eraserToolSettings: some View {
        VStack(alignment: .leading, spacing: .verticalSpace) {
            SettingsSelectorView(
                title: .eraser,
                selectedOption: noteSettings.toolEraserType,
                options: [.init(title: .pixel,
                                data: ToolEraserType.pixel),
                          .init(title: .stroke,
                                data: .vector)]
            )
        }
    }
    
    private func toolsConfigurators(tools: Binding<[CanvasTool]>) -> some View {
        VStack(alignment: .leading, spacing: .verticalSpace) {
            separatorView
            titleView(.toolsConfiguator,
                      with: .constant(.white),
                      isActive: .constant(false))
            
            let onlyCanvasTools = tools.filter { $0.sizes.isNotEmpty && $0.type.wrappedValue != .eraserTool }
            ForEach(onlyCanvasTools.indices, id: \.self) { index in
                HStack {
                    Text(onlyCanvasTools[index].wrappedValue.descriptiveName)
                        .font(titleFont)
                        .foregroundColor(.colorTextPrimary)
                        .padding(.trailing)
                    Spacer()
                    ToolConfiguratorView(tool: onlyCanvasTools[index])
                }
                .zIndex(Double(onlyCanvasTools.count - index))
            }
            
            eraserToolSettings
                .onChange(of: noteSettings.toolEraserType.wrappedValue) { newValue in
                    state.changeEraserType(eraserType: newValue, tools: tools)
                }

            ActionButton(data:
                    .init(title: .magicButtonEditor,
                          icon: .iconNotesMagicButtons)
            ) {
                state.showMagicButtonEditor.toggle()
            }
            .popup(isPresented: $state.showMagicButtonEditor) {
                MagicButtonEditorView(
                    magicTools: noteSettings.magicButtonsSettings
                )
            }
            .padding([.top, .bottom], .verticalSpace)
        }
    }
    
    private func titleView(
        _ title: String,
        with selectedColor: Binding<Color>,
        canActivate: Bool = false,
        isActive: Binding<Bool> = .constant(true)
    ) -> some View {
        HStack(alignment: .center, spacing: 0) {
            Text(title)
                .font(titleFont)
                .foregroundColor(.colorTextPrimary)
                .padding(.trailing)
            
            if canActivate {
                Toggle("", isOn: isActive)
                    .padding()
                    .toggleStyle(SwitchToggleStyle(tint: .colorPrimary))
                    .labelsHidden()
                    .padding(0)
            }
            
            Spacer()
            
            if isActive.wrappedValue {
                titleColorSelector(title: String.color,
                                   selectedColor: selectedColor)
            }
        }
    }
    
    private func titleColorSelector(
        title: String,
        selectedColor: Binding<Color>
    ) -> some View {
        HStack(alignment: .center) {
            Text(title)
                .font(titleFont)
                .foregroundColor(.colorTextPrimary)
            
            colorSelector(selectedColor)
        }
    }
    
    private func settingsSelector<T: Comparable>(
        title: String,
        options: [OptionSelectorView<T>.Option],
        selectedOption: Binding<T>
    ) -> some View {
        HStack {
            Text(title)
                .font(titleFont)
                .foregroundColor(.colorTextPrimary)
                .padding(.horizontal)
            
            Spacer()
            
            OptionSelectorView(
                selectedOption: selectedOption,
                options: options
            )
            .frame(width: fixedWindowSize.proportionalWidth(with: .componentOptionSelector))
        }
    }
    
    private func colorSelector(_ selectedColor: Binding<Color>) -> some View {
        ColorPicker("",
                    selection: selectedColor)
        .frame(
            width: fixedWindowSize.proportionalWidth(with: .colorSize),
            height: fixedWindowSize.proportionalHeight(with: .colorSize)
        )
    }
    
    private var separatorView: some View {
        Rectangle()
            .frame(height: 1)
            .frame(maxWidth: .infinity)
            .foregroundColor(Color.colorTextPrimary.opacity(0.5))
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let placeHolderHeight: CGFloat = 82
    static let horizontalPadding: CGFloat = 150
    static let horizontalSpace: CGFloat = 40
    static let verticalSpace: CGFloat = 20
    static let colorSize: CGFloat = 60
    static let singleStep: CGFloat = 1.0
    static let buttonComponentSize: CGFloat = 120
    static let componentOptionSelector: CGFloat = 464
    static let componentDropdownNumbers: CGFloat = 80
    static let componentDropdownText: CGFloat = 216
    static let cornerRadius: CGFloat = 8
}

private extension ClosedRange<CGFloat> {
    static let zeroToTenRange: ClosedRange<CGFloat> = 0.0...10.0
}

struct SettingsConfigurationView_Previews: PreviewProvider {
    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            GeometryReader { geometryProxy in
                VStack(spacing: 0) {
                    VStack(spacing: 0) {
                        SettingsConfigurationView(state: settingsState)
                    }
                    .background(Color.white)
                    .cornerRadius(16)
                    .padding(.vertical)
                    .padding(.horizontal, 20)
                    .shadow(color: .colorShadow, radius: 4)
                }
                .frame(maxWidth: geometryProxy.size.width / 2,
                       maxHeight: .infinity)
                .background(Color.colorBackgroundLightest)
            }
            .previewDevice(PreviewDevice(rawValue: deviceName))
            .previewDisplayName(deviceName)
        }
    }
}

// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI
import Combine

class StageRunViewData: ObservableObject {
    var id: UUID
    @Published var num: String = ""
    @Published var numError: String?
    @Published var time: String = ""
    @Published var name: String = ""
    @Published var nameError: String?
    @Published var needLights: Bool = false
    @Published var distance: String = ""
    @Published var distanceError: String?
    @Published var isSelected: Bool = false

    var areRequiredFieldsValid: Bool = false

    private var cancellables = Set<AnyCancellable>()

    init(id: UUID, num: String, time: String, name: String, needLights: Bool, distance: String, isSelected: Bool) {
        self.id = id
        self.num = num
        self.time = time
        self.name = name
        self.needLights = needLights
        self.distance = distance
        self.isSelected = isSelected

        setObservers()
    }

    private var areFieldsValid: AnyPublisher<Bool, Never> {
        Publishers.CombineLatest3($num, $name, $distance)
            .map { [weak self] num, name, distance in
                self?.numError = self?.numValidation()
                self?.nameError = self?.nameValidation()
                self?.distanceError = self?.distanceValidation()

                return self?.numError == nil &&
                self?.nameError == nil &&
                self?.distanceError == nil
            }
            .eraseToAnyPublisher()
    }

    private func setObservers() {
        areFieldsValid
            .assign(to: \.areRequiredFieldsValid, on: self)
            .store(in: &cancellables)
    }

    private func numValidation() -> String? {
        if num.isNotEmpty {
            return nil
        } else {
            return .fieldErrorInvalidFormat
        }
    }

    private func nameValidation() -> String? {
        if name.isNotEmpty && name.validate(with: String.regexStageName) {
            return nil
        } else {
            return nil
            //return .fieldErrorInvalidFormat
        }
    }

    private func distanceValidation() -> String? {
        if distance.isNotEmpty && distance.mapToDistance != nil {
            return nil
        } else {
            return .fieldErrorInvalidFormat
        }
    }
}

struct StageRunView: View {
    // MARK: - View objects
    @ObservedObject var state: CoverState
    @ObservedObject var stageRunData: StageRunViewData

    // MARK: - Private properties
    @State private var showStartTimePicker = false
    
    private var onChange: (() -> Void)? = nil
    private var backgroundColor: Color {
        stageRunData.isSelected ? .colorPrimary.opacity(0.25) : .white
    }

    // MARK: - Initializers
    init(state: CoverState,
         stageRunData: StageRunViewData,
         onChange: (() -> Void)? = nil) {
        self.state = state
        self.stageRunData = stageRunData
        self.onChange = onChange
    }
    
    // MARK: - View body
    var body: some View {
        HStack(alignment: .center) {
            SelectionButton(isSelected: $stageRunData.isSelected) { isSelected in
                state.onSelectStageRun(stageRunData)
            }

            TextFieldView(
                text: $stageRunData.num,
                isFieldEnabled: state.stageTypeSelected == .specialStage,
                textAlignment: .center,
                componentHeight: .fieldHeight,
                charactersLimit: Constants.charactersRunNumLimit
            )
            .frame(width: fixedWindowSize.proportionalWidth(with: .stageNumberWidth))
            .onChange(of: stageRunData.num) { newValue in
                // Filtra los caracteres según la regex y actualiza el campo si hay cambios
                let filteredValue = newValue.filter { String($0).range(of: String.regexStageNum, options: .regularExpression) != nil }

                if filteredValue != newValue {
                    stageRunData.num = filteredValue
                }

                onChange?()
            }

            TextFieldView(
                text: $stageRunData.time,
                isFieldEnabled: false,
                textAlignment: .center,
                componentHeight: .fieldHeight
            )
            .frame(width: fixedWindowSize.proportionalWidth(with: .stageTimeWidth))
            .onTapGesture {
                showStartTimePicker.toggle()
            }
            .popup(isPresented: $showStartTimePicker) {
                TimePickerView { hours, minutes in
                    stageRunData.time = StartTime(hours: hours,
                                                  minutes: minutes,
                                                  seconds: 0).toFormattedShortTime
                }
            }

            TextFieldView(text: $stageRunData.name,
                          textAutocapitalization: .never,
                          componentHeight: .fieldHeight,
                          fieldError: stageRunData.nameError,
                          charactersLimit: Constants.charactersRunNameLimit)
            .onChange(of: stageRunData.name) { _ in
                onChange?()
            }

            LightsButton(isOn: $stageRunData.needLights) { _ in
                onChange?()
            }

            TextFieldView(text: $stageRunData.distance,
                          textAlignment: .center,
                          componentHeight: .fieldHeight,
                          inputType: .numberPad,
                          fieldError: stageRunData.distanceError,
                          charactersLimit: Constants.charactersDistanceLimit)
            .frame(width: fixedWindowSize.proportionalWidth(with: .stageDistanceWidth))
            .onChange(of: stageRunData.distance) { _ in
                onChange?()
            }

            ActionButton(data: .init(icon: .iconNotesTrash,
                                     squared: true,
                                     squaredSize: .fieldHeight)) {
                state.onRemoveStageRun(stageRunData)
            }
        }
        .padding(.vertical, .padding)
        .padding(.horizontal)
        .background(backgroundColor)
        .frame(height: fixedWindowSize.proportionalHeight(with: .componentHeight))
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let componentHeight: CGFloat = 98
    static let fieldHeight: CGFloat = 88
    static let stageNumberWidth: CGFloat = 160
    static let stageTimeWidth: CGFloat = 220
    static let stageDistanceWidth: CGFloat = 240
    static let padding: CGFloat = 8
}

// MARK: - View previews
struct StageRunView_Previews: PreviewProvider {
    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            GeometryReader { geometryProxy in
                VStack(alignment: .leading) {
                    StageRunView(state: coverState,
                                 stageRunData: stageRunViewData)
                    Spacer()
                }
                .padding(.top)
                .frame(maxWidth: .infinity,
                       maxHeight: .infinity,
                       alignment: .top)
            }
            .previewDevice(PreviewDevice(rawValue: deviceName))
            .previewDisplayName(deviceName)
        }
    }
}

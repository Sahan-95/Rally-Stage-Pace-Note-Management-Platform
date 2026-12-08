// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

struct EditFinishTimeView: View {
    // MARK: - View objects
    @Environment(\.popupIsPresented) private var popupIsPresented

    // MARK: - Public properties
    private var finishTime: Double?
    var onSave: (_ finishTime: Double) -> Void
    
    // MARK: - Private properties
    @State private var selectedHour: Int
    @State private var selectedMinute: Int
    @State private var selectedSecond: Int
    @State private var selectedDecimal: Int

    private let availableHours: [Int] = Array(stride(from: 0, through: 23, by: 1))
    private let availableMinutes: [Int] = Array(stride(from: 0, through: 59, by: 1))
    private let availableSeconds: [Int] = Array(stride(from: 0, through: 59, by: 1))
    private let availableDecimals: [Int] = Array(stride(from: 0, through: 9, by: 1))
    
    init(
        finishTime: Double,
        onSave: @escaping (_ finishTime: Double) -> Void
    ) {
        self.finishTime = finishTime
        self.onSave = onSave
        
        let intFinishTime = Int(finishTime)
        
        _selectedHour    = State(initialValue: (intFinishTime / 3600))
        _selectedMinute  = State(initialValue: (intFinishTime / 60) % 60)
        _selectedSecond  = State(initialValue: intFinishTime % 60)
        _selectedDecimal = State(initialValue: Int((finishTime.truncatingRemainder(dividingBy: 1)) * 10))
    }
    
    // MARK: - View Body
    var body: some View {
        VStack {
            Spacer()

            VStack(spacing: 20) {
                Text(String.finishTime)
                    .font(.bold22)
                    .foregroundColor(.colorTextTabbar)
                    .padding(.top)
                    .padding(.horizontal)

                HStack {
                    VStack(spacing: 8) {
                        Text(String.hoursShort)
                            .font(.regular20)
                            .foregroundColor(.colorTextTabbar)

                        Picker("", selection: $selectedHour) {
                            ForEach(availableHours, id: \.self) { hour in
                                let isSelectedHour = selectedHour == hour
                                Text(String(format: "%02d", hour))
                                    .font(isSelectedHour ? .bold30 : .bold20)
                                    .foregroundColor(isSelectedHour ? .colorPrimary : .colorTextTabbar)
                            }
                        }
                        .pickerStyle(WheelPickerStyle())
                        .labelsHidden()
                        .frame(width: fixedWindowSize.proportionalWidth(with: .componentTimeWidth))
                        .background(Color.grayLightest)
                        .cornerRadius(4)
                    }

                    Text(":")
                        .font(.bold30)
                        .foregroundColor(.colorPrimary)
                        .padding(.top, .paddingSeparatorTop)

                    VStack(spacing: 8) {
                        Text(String.minutesShort)
                            .font(.regular20)
                            .foregroundColor(.colorTextTabbar)

                        Picker("", selection: $selectedMinute) {
                            ForEach(availableMinutes, id: \.self) { minutes in
                                let isSelectedMinutes = selectedMinute == minutes
                                Text(String(format: "%02d", minutes))
                                    .font(isSelectedMinutes ? .bold30 : .bold20)
                                    .foregroundColor(isSelectedMinutes ? .colorPrimary : .colorTextPrimary)
                            }
                        }
                        .pickerStyle(WheelPickerStyle())
                        .labelsHidden()
                        .frame(width: fixedWindowSize.proportionalWidth(with: .componentTimeWidth))
                        .background(Color.grayLightest)
                        .cornerRadius(4)
                    }
                    
                    Text(":")
                        .font(.bold30)
                        .foregroundColor(.colorPrimary)
                        .padding(.top, .paddingSeparatorTop)

                    VStack(spacing: 8) {
                        Text(String.secondsShort)
                            .font(.regular20)
                            .foregroundColor(.colorTextTabbar)

                        Picker("", selection: $selectedSecond) {
                            ForEach(availableSeconds, id: \.self) { seconds in
                                let isSelectedSeconds = selectedSecond == seconds
                                Text(String(format: "%02d", seconds))
                                    .font(isSelectedSeconds ? .bold30 : .bold20)
                                    .foregroundColor(isSelectedSeconds ? .colorPrimary : .colorTextPrimary)
                            }
                        }
                        .pickerStyle(WheelPickerStyle())
                        .labelsHidden()
                        .frame(width: fixedWindowSize.proportionalWidth(with: .componentTimeWidth))
                        .background(Color.grayLightest)
                        .cornerRadius(4)
                    }
                    
                    Text(".")
                        .font(.bold30)
                        .foregroundColor(.colorPrimary)
                        .padding(.top, .paddingSeparatorTop)

                    VStack(spacing: 8) {
                        Text(String.decimalsShort)
                            .font(.regular20)
                            .foregroundColor(.colorTextTabbar)

                        Picker("", selection: $selectedDecimal) {
                            ForEach(availableDecimals, id: \.self) { decimals in
                                let isSelectedDecimals = selectedDecimal == decimals
                                Text(String(format: "%01d", decimals))
                                    .font(isSelectedDecimals ? .bold30 : .bold20)
                                    .foregroundColor(isSelectedDecimals ? .colorPrimary : .colorTextPrimary)
                            }
                        }
                        .pickerStyle(WheelPickerStyle())
                        .labelsHidden()
                        .frame(width: fixedWindowSize.proportionalWidth(with: .componentTimeWidth))
                        .background(Color.grayLightest)
                        .cornerRadius(4)
                    }
                }

                HStack(spacing: .padding) {
                    ActionButton(data: .init(title: String.cancel)) {
                        popupIsPresented?.wrappedValue = false
                    }

                    ActionButton(data: .init(title: String.save)) {
                        popupIsPresented?.wrappedValue = false
                        
                        let hours = (Double(selectedHour) * 3600)
                        let minutes = (Double(selectedMinute) * 60)
                        let seconds = (Double(selectedSecond))
                        let decimals = Double(selectedDecimal).truncatingRemainder(dividingBy: 10) * 0.1
                        
                        let dvalue: Double = Double(hours + minutes + seconds + decimals)
                        
                        onSave(dvalue)
                    }
                }
            }
            .padding()
            .frame(maxWidth: .infinity)
            .background(Color.white)
            .cornerRadius(.cornerRadius)
            .shadow(color: Color.colorShadow, radius: .cornerRadius)

            Spacer()
        }
        .padding(.horizontal, .padding)
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let cornerRadius: CGFloat = 8
    static let padding: CGFloat = 40
    static let paddingSeparatorTop: CGFloat = 30
    static let componentTimeWidth: CGFloat = 160
}

// MARK: - View Previews
struct EditFinishTimeView_Previews: PreviewProvider {
    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            GeometryReader { geometryProxy in
                VStack {
                    EditTotalDistanceView(
                        state: HeaderNotesNState()
                    )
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

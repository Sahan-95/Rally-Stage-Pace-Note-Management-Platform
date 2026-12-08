// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

struct StartTimePickerView: View {
    // MARK: - View objects
    @Environment(\.popupIsPresented) private var popupIsPresented

    // MARK: - Public properties
    private var time: StartTime?
    var onSave: (_ hour: Int, _ minute: Int, _ second: Int) -> Void

    // MARK: - Private properties
    @State private var selectedHour: Int
    @State private var selectedMinute: Int
    @State private var selectedSecond: Int

    private let availableHours: [Int] = Array(stride(from: 0, through: 23, by: 1))
    private let availableMinutes: [Int] = Array(stride(from: 0, through: 59, by: 1))
    private let availableSeconds: [Int] = Array(stride(from: 0, through: 59, by: 1))

    init(
        time: StartTime,
        onSave: @escaping (_ hour: Int, _ minute: Int, _ second: Int) -> Void
    ) {
        self.time = time
        self.onSave = onSave
                
        _selectedHour    = State(initialValue: time.hours)
        _selectedMinute  = State(initialValue: time.minutes)
        _selectedSecond  = State(initialValue: time.seconds)
    }
    
    // MARK: - View Body
    var body: some View {
        VStack {
            Spacer()

            VStack(spacing: 20) {
                Text(String.titleSelectStartTime)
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
                                let isSelectedSecond = selectedSecond == seconds
                                Text(String(format: "%02d", seconds))
                                    .font(isSelectedSecond ? .bold30 : .bold20)
                                    .foregroundColor(isSelectedSecond ? .colorPrimary : .colorTextPrimary)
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
                        onSave(selectedHour,
                               selectedMinute,
                               selectedSecond)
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
struct StartTimePickerView_Previews: PreviewProvider {
    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            GeometryReader { geometryProxy in
                VStack {
                    StartTimePickerView (time: .init(hours: 0, minutes: 0, seconds: 0)) { hour, minute, second in
                        
                    }
                    
                }
                .frame(maxWidth: .infinity,
                       maxHeight: .infinity,
                       alignment: .center)
            }
            .background(Color.colorBackgroundGrayLight)
            .previewDevice(PreviewDevice(rawValue: deviceName))
            .previewDisplayName(deviceName)
        }
    }
}

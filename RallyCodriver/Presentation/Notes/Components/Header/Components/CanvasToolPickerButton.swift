// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI
import PencilKit

struct CanvasToolPickerButton<Content: View>: View {
    // MARK: - Public properties
    var tool: CanvasTool
    var iconView: Content
    var isDropdownEnabled: Bool = true
    var isShowDropdownOnTap: Bool = false
    var backgroundDefaultColor: Color = .white
    var backgroundSelectedColor: Color = .colorPrimary
    /// Optional override to consider the tool active even if its internal `isActive` flag is not set.
    /// This is used to keep the header UI in sync with the `CanvasState.currentTool`.
    var isActiveOverride: Bool = false
    var toolSelected: ((CanvasTool) -> Void)? = nil

    // MARK: - Private properties
    @State private var orientation = UIDevice.current.orientation
    @State private var showDropdown: Bool = false

    private var backgroundColor: Color {
        let active = isActiveOverride || tool.isActive
        return active ? backgroundSelectedColor : backgroundDefaultColor
    }

    private var canShowDropdown: Bool {
        isDropdownEnabled && !tool.values.isEmpty
    }

    private var showDropdownOnTap: Bool {
        isDropdownEnabled && isShowDropdownOnTap
    }

    // MARK: - View body
    var body: some View {
        Button {
        } label: {
            iconView
        }
        .aspectRatio(1, contentMode: .fit)
        .frame(
            maxWidth: fixedWindowSize.proportionalWidth(with: .componentSize),
            maxHeight: fixedWindowSize.proportionalHeight(with: .componentSize)
        )
        .detectOrientation($orientation)
        .background(backgroundColor)
        .cornerRadius(.cornerRadius)
        .background(
            LinearGradient(
                gradient: Gradient(colors: [.clear, (isDropdownEnabled && showDropdown) ? Color.grayLight : .clear]),
                startPoint: .top,
                endPoint: .bottom
            )
        )
        .simultaneousGesture(
            LongPressGesture(minimumDuration: Constants.longPressureDuration)
                .onEnded { _ in
                    if isDropdownEnabled && !showDropdownOnTap {
                        onActionShowDropdown()
                    } else if !isDropdownEnabled {
                        // For tools with disabled old dropdown (e.g. inking tools),
                        // long press triggers toolSelected same as tap
                        toolSelected?(tool)
                    }
                }
        )
        .simultaneousGesture(
            TapGesture().onEnded { _ in
                if showDropdownOnTap {
                    onActionShowDropdown()
                } else {
                    showDropdown = false
                    // For inking tools (isDropdownEnabled == false), the
                    // toolSelected closure manages activeDropdownToolId and
                    // broadcasting via HeaderToolbarNView.onChange.  Calling
                    // onShowDropDown(nil) here would race with that and
                    // immediately close the dropdown that just opened,
                    // requiring a second tap.  Only broadcast nil for the
                    // legacy dropdown path (non-inking tools).
                    if isDropdownEnabled {
                        onShowDropDown(nil)
                    }
                    toolSelected?(tool)
                }
            }
        )
        .overlay(alignment: .top) {
            if (canShowDropdown && showDropdown) {
                DropdownButton(orientation: $orientation,
                               showDropdown: $showDropdown,
                               tool: tool,
                               toolSelected: toolSelected)
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: Notification.notificationToolDropdown)) { toolDropdownID in
            if isDropdownEnabled && showDropdown {
                showDropdown = tool.id == (toolDropdownID.object as? String)
            }
        }
    }

    private func onActionShowDropdown() {
        showDropdown.toggle()
        if (showDropdown) {
            onShowDropDown(tool.id)
        }
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let componentSize: CGFloat = 94
    static let cornerRadius: CGFloat = 8
}

struct CanvasToolPickerButton_Previews: PreviewProvider {
    private static var iconView: some View {
        VStack {
            tool.icon!
                .resizable()
                .renderingMode(.template)
                .foregroundColor(.colorTextTabbar)
                .frame(
                    width: 30,
                    height: 30
                )
        }
        .frame(maxWidth: .infinity,
               maxHeight: .infinity)
    }

    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            GeometryReader { geometryProxy in
                VStack {
                    CanvasToolPickerButton(tool: tool,
                                           iconView: iconView,
                                           isDropdownEnabled: true,
                                           isShowDropdownOnTap: false)
                }
                .padding(20)
                .background(Color.grayDark)
            }
            .previewDevice(PreviewDevice(rawValue: deviceName))
            .previewDisplayName(deviceName)
        }
    }
}

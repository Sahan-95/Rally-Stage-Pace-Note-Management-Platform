// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation

extension Notification {
    static let notificationToolDropdown = Notification.Name("TOOL_SHOW_DROPDOWN")
    static let notificationArchiveUpdated = Notification.Name("ARCHIVE_UPDATED")
    static let notificationArchiveChanged = Notification.Name("ARCHIVE_CHANGED")
    static let notificationPdfClosed = Notification.Name("PDF_CLOSED")
    static let notificationInsertIconStamp = Notification.Name("INSERT_ICON_STAMP")
    static let notificationSettingsSaved = Notification.Name("SETTINGS_SAVED")
    static let keyNotificationFromURL = "fromURL"
    static let keyNotificationToURL = "toURL"
}

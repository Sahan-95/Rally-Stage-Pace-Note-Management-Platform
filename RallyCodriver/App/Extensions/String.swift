// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation

extension Optional where Wrapped == String {
    var isEmptyOrNil: Bool {
        return self?.isEmpty ?? true
    }
}

extension String {
    static let regexTextString: String = "^[a-zA-Z0-9 ]+$"
    //static let regexStageName: String = "^[a-zA-ZÀ-ÿ0-9](?:[a-zA-ZÀ-ÿ0-9- ]*[a-zA-ZÀ-ÿ0-9])?$"
    static let regexStageName: String = "^[a-zA-Z0-9](?:[a-zA-Z0-9- ]*[a-zA-Z0-9])?$"
    static let regexFolderName: String = "^[a-zA-ZÀ-ÿ0-9](?:[a-zA-ZÀ-ÿ0-9- ]*[a-zA-ZÀ-ÿ0-9])?$"
    static let regexStageNum: String = "^[a-zA-Z0-9]+$"
    
    var boolValue: Bool {
        (self as NSString).boolValue
    }

    var doubleValue: Double? {
        Double(self)
    }

    var intValue: Int? {
        Int(self)
    }

    var localized: String {
        NSLocalizedString(self, tableName: nil, value: "", comment: "\(self)_comment")
    }

    func localized(with argument: CVarArg) -> String {
        String(format: localized, argument)
    }

    func localized(with arguments: [CVarArg]) -> String {
        String(format: localized, arguments)
    }
    
    func removingWhitespaces() -> String {
        components(separatedBy: .whitespaces).joined()
    }

    /// Natural alphanumeric comparison used for list ordering (e.g. A1, A2, A10).
    func alphanumericCompare(_ other: String) -> ComparisonResult {
        localizedStandardCompare(other)
    }

    var mapToDistance: Double? {
        let distanceFormatted = self.components(separatedBy: " ")

        guard let distanceValue = distanceFormatted[safe: 0]?.replacingOccurrences(of: ",", with: ".").doubleValue else {
            return nil
        }

        return distanceValue
    }

    func validate(with regex: String?) -> Bool {
        guard let regex,
              let regexValidation = try? NSRegularExpression(pattern: regex) else {
            return true
        }

        let range = NSRange(self.startIndex..<self.endIndex, in: self)
        return regexValidation.matches(in: self, range: range).count > 0
    }
    
    func toDate(withFormat format: String = "yyyy-MM-dd HH:mm:ss") -> Date? {
            let dateFormatter = DateFormatter()
            dateFormatter.dateFormat = format
            return dateFormatter.date(from: self)
        }
}

extension String {
    // MARK: - Commons app
    public static var sendEmailDefaultContact: String { "mailto:help@mail.com" }
    public static var sendEmailContact: String { "mailto:%@" }
    public static var callContactNumber: String { "tel://%@" }
    public static var appStoreOpenApp: String { "itms-apps://apple.com/app/XXXXXXXX" }
    public static var actionBackTitle: String { "action_back_title".localized }
    public static var appVersion: String { "app_version".localized }

    // MARK: - Errors
    public static var errorUnknown: String { "error_unknow".localized }

    // MARK: - Validations
    public static var validationPasswordLowercase: String { "field_password_lowercase_letter".localized }
    public static var validationPasswordUppercase: String { "field_password_uppercase_letter".localized }
    public static var validationPasswordNumbers: String { "field_password_numbers".localized }
    public static var validationPasswordLength: String { "field_password_length".localized }
    public static var validationEmailFormat: String { "field_email_format".localized }

    // MARK: COMMONS
    public static var titleFolder: String { "title_folder".localized }
    public static var titleTimeCard: String { "title_time_card".localized }
    public static var titleNewDocument: String { "title_new_document".localized }
    public static var titleActiveDocuments: String { "title_active_documents".localized }
    public static var deleteActiveDocuments: String { "delete_active_documents".localized }
    public static var moveToTrash: String { "move_to_trash".localized }
    public static var delete: String { "delete".localized }
    public static var remove: String { "remove".localized }
    public static var share: String { "share".localized }
    public static var export: String { "export".localized }
    public static var `continue`: String { "continue".localized }
    public static var move: String { "move".localized }
    public static var select: String { "select".localized }
    public static var done: String { "done".localized }
    public static var start: String { "start".localized }
    public static var stop: String { "stop".localized }
    public static var confirm: String { "confirm".localized }
    public static var overwrite: String { "overwrite".localized }
    public static var automatic: String { "automatic".localized }
    public static var manual: String { "manual".localized }
    public static var reset: String { "reset".localized }
    public static var edit: String { "edit".localized }
    public static var time: String { "time".localized }
    public static var total: String { "total".localized }
    public static var on: String { "on".localized }
    public static var off: String { "off".localized }
    public static var save: String { "save".localized }
    public static var cancel: String { "cancel".localized }
    public static var create: String { "create".localized }
    public static var none: String { "alignment_none".localized }
    public static var document: String { "document".localized }
    public static var hoursShort: String { "hours_short".localized }
    public static var minutesShort: String { "minutes_short".localized }
    public static var secondsShort: String { "seconds_short".localized }
    public static var decimalsShort: String { "decimals_short".localized }
    public static var rename: String { "rename".localized }
    public static var copyTo: String { "copy_to".localized }
    public static var moveTo: String { "move_to".localized }
    public static var shakedown: String { "shakedown".localized }
    public static var qualifying: String { "qualifying".localized }
    public static var importTo: String { "import_to".localized }
    public static var modeN: String { "modeN".localized }
    public static var modeR: String { "modeR".localized }
    public static var modeP: String { "pages".localized }
    public static var change: String { "change".localized }
    public static var close: String { "close".localized }
    public static var `default`: String { "default".localized }
    public static var kms: String { "KMS".localized }
    public static var miles: String { "MI".localized }
    public static var lights: String { "lights".localized }
    public static var pdf: String { "pdf".localized }
    public static var exit: String { "exit".localized }
    public static var add: String { "add".localized }
    public static var active: String { "active".localized }
    public static var ok: String { "ok".localized }
    public static var sos: String { "sos".localized }

    // MARK: HOME
    public static var titleTabbarHome: String { "tabbar_home".localized }
    public static var titleTabbarDocuments: String { "tabbar_documents".localized }
    public static var titleTabbarTemplates: String { "tabbar_templates".localized }
    public static var titleTabbarRegulations: String { "tabbar_regulations".localized }
    public static var titleTabbarCalendar: String { "tabbar_calendar".localized }
    public static var titleTabbarSettings: String { "tabbar_settings".localized }
    public static var selectRallyOnAction: String { "select_rally_on_action".localized }

    // MARK: Folders
    public static var documentsFiles: String { "documents_files".localized }
    public static var documentsFolder: String { "documents_folder".localized }
    public static var documentsSearchFile: String { "documents_search_file".localized }
    public static var documentsRenameFile: String { "documents_rename_file".localized }
    public static var documentsCreateFileTitle: String { "documents_create_file".localized }
    public static var documentsModalDeleteFileTitle: String { "documents_modal_delete_file_title".localized }
    public static var documentsModalDeleteFolderTitle: String { "documents_modal_delete_folder_title".localized }
    public static var documentsModalOverwriteFileTitle: String { "documents_modal_overwrite_file_title".localized }
    public static var documentsModalFolderYearTitle: String { "documents_modal_folder_year_title".localized }
    public static var documentsModalFolderCreateTitle: String { "documents_modal_folder_create_title".localized }
    public static var documentsModalFolderCreateField: String { "documents_modal_folder_create_field".localized }
    public static var folderYear: String { "folder_year".localized }
    public static var folderChampionship: String { "folder_championship".localized }
    public static var folderRally: String { "folder_rally".localized }
    public static var personalDocuments: String { "personal_Documents".localized }
    public static var searchFieldTitle: String { "search_field_title".localized }
    public static var searchResultTitle: String { "search_result_title".localized }
    public static var modalArchiveRenameTitle: String { "documents_modal_archive_rename_title".localized }
    public static var modalArchiveRenameField: String { "documents_modal_archive_rename_field".localized }
    public static var documentActiveAdd: String { "document_active_add".localized }
    public static var documentActiveRemove: String { "document_active_remove".localized }
    public static var documentActiveTitle: String { "document_active_title".localized }
    public static var documentActiveError: String { "document_active_error".localized }

    // MARK: - GLOBAL SETTINGS
    public static var newSettings: String { "new_settings".localized }
    public static var settingsTemplate: String { "settings_template".localized }
    public static var settingsApp: String { "settings_app".localized }
    public static var settingsCodriverProfile: String { "settings_codriver_profile".localized }
    public static var settingsNotebooks: String { "settings_notebooks".localized }
    public static var settingsTrash: String { "settings_trash".localized }
    public static var settingsTrashTitle: String { "settings_trash_title".localized }
    public static var settingsTrashButton: String { "settings_trash_button".localized }
    public static var settingsTrashNotFiles: String { "settings_trash_not_files".localized }
    public static var settingsTrashEmptyTrashAfter: String { "settings_trash_empty_trash_after".localized }

    // MARK: - CODRIVER PROFILE
    public static var fieldCodriverName: String { "field_codriver_name".localized }
    public static var name: String { "name".localized }
    public static var fieldCodriverLastName: String { "field_codriver_last_name".localized }
    public static var lastName: String { "last_name".localized }
    public static var fieldCodriverNickname: String { "field_codriver_nickname".localized }
    public static var birthDate: String { "birth_date".localized }
    public static var language: String { "language".localized }
    public static var codriverLogo: String { "codriver_logo".localized }
    public static var changeLogo: String { "change_logo".localized }
    public static var removeLogo: String { "remove_logo".localized }
    public static var actionSaveProfile: String { "action_save_profile".localized }

    // MARK: - CODRIVER APP
    public static var website: String { "website".localized }
    public static var userManual: String { "user_manual".localized }
    public static var privacyPolitics: String { "privacy_politics".localized }
    public static var legalText: String { "legal_text".localized }
    public static var contactEmail: String { "contact_email".localized }
    public static var sendEmail: String { "send_email".localized }

    // MARK: - RALLY
    public static var titleRallyOnAction: String { "title_rally_on_action".localized }

    // MARK: - COVER
    public static var coverTitle: String { "cover_title".localized }
    public static var titleCoverCreateDocument: String { "title_cover_create_document".localized }
    public static var titleCoverSelectType: String { "title_cover_select_type".localized }
    public static var fieldCoverYear: String { "field_cover_year".localized }
    public static var fieldCoverChampionship: String { "field_cover_championship".localized }
    public static var fieldCoverRally: String { "field_cover_rally".localized }
    public static var fieldCoverFileName: String { "field_cover_file_name".localized }
    public static var fieldCoverDocumentName: String { "field_cover_document_name".localized }
    public static var fieldCoverStageName: String { "field_cover_stage_name".localized }
    public static var fieldCoverDriver: String { "field_cover_driver".localized }
    public static var fieldCoverCar: String { "field_cover_car".localized }
    public static var actionStartNotes: String { "action_start_notes".localized }
    public static var actionRestartNotes: String { "action_restart_notes".localized }
    public static var actionExportPdf: String { "action_export_pdf".localized }
    public static var actionDuplicateDocument: String { "action_duplicate_document".localized }
    public static var actionSaveDocument: String { "action_save_document".localized }
    public static var actionAddStage: String { "action_add_stage".localized }
    public static var fieldErrorInvalidFormat: String { "field_error_invalid_format".localized }
    public static var stageSpecialStage: String { "stage_special_stage".localized }
    public static var stageShakedownQualifying: String { "stage_shakedown_qualifying".localized }
    public static var stageTest: String { "stage_test".localized }
    public static var stageNotebook: String { "stage_notebook".localized }
    public static var actionAvailableSplits: String { "action_available_splits".localized }
    public static var actionAvailableSplitsToCompare: String { "action_available_splits_compare".localized }
    public static var actionEmptySplitsToCompare: String { "action_empty_splits_compare".localized }
    public static var selectSplit: String { "select_split".localized }
    public static var finishTime: String { "finish_time".localized }
    public static var runDate: String { "run_date".localized }
    public static var splitNumber: String { "split_number".localized }
    public static var runTitle: String { "run_title".localized }
    public static var startTitle: String { "start_title".localized }
    public static var splits: String { "splits".localized }
    public static var importSplits: String { "import_splits".localized }
    public static var selectedSplitTitle: String { "selected_split_title".localized }
    public static var unselect: String { "unselect".localized }
    public static var compareSplitsDocumentsTitle: String { "compare_splits_documents_title".localized }
    public static var editFinishTime: String { "edit_finish_time".localized }
    public static var notCompareTime: String { "not_compare_time".localized }

    // MARK: - STAGE INFO
    public static var stageInfoTitle: String { "stage_info_title".localized }
    public static var stageInfoDescription: String { "description".localized }
    public static var ratings: String { "ratings".localized }
    public static var audioFiles: String { "audio_files".localized }
    public static var tyres: String { "tyres".localized }
    public static var first: String { "first".localized }
    public static var second: String { "second".localized }
    public static var stageDescriptionPlaceholder: String { "stage_description_placeholder".localized }
    public static var stageInfoRatingGrip: String { "stage_info_rating_grip".localized }
    public static var stageInfoRatingGravel: String { "stage_info_rating_gravel".localized }
    public static var stageInfoRatingBumpiness: String { "stage_info_rating_bumpiness".localized }
    public static var stageInfoRatingWidth: String { "stage_info_rating_width".localized }
    public static var stageInfoRatingSpeed: String { "stage_info_rating_speed".localized }
    public static var stageInfoRatingCuts: String { "stage_info_rating_cuts".localized }
    public static var stageInfoRatingPuncture: String { "stage_info_rating_puncture".localized }
    public static var stageInfoRatingDirtiness: String { "stage_info_rating_dirtiness".localized }
    public static var tyresAv: String { "tyres_av".localized }
    public static var tyresAr: String { "tyres_ar".localized }
    public static var tyresSpare: String { "tyres_spare".localized }
    public static var tyresElection: String { "tyres_election".localized }
    public static var tyresPressuresTemperature: String { "tyres_pressures_temperature".localized }
    public static var tyresPressuresTemperaturePlaceholder: String { "tyres_pressures_temperature_placeholder".localized }

    // MARK: - NOTES
    public static var titleNoteMode: String { "title_note_mode".localized }
    public static var cleanPage: String { "clean_page".localized }
    public static var addPageBefore: String { "add_page_before".localized }
    public static var addPageAfter: String { "add_page_after".localized }
    public static var addPage: String { "add_page".localized }
    public static var insertPicture: String { "insert_picture".localized }
    public static var importPages: String { "import_pages".localized }
    public static var split: String { "split".localized }
    public static var deletePage: String { "delete_pages".localized }
    public static var confirmDeletePage: String { "confirm_delete_page".localized }
    public static var deletePageActionTitle: String { "delete_pages_action_title".localized }
    public static var ssStartTime: String { "ss_start_time".localized }
    public static var totalTripDistance: String { "total_trip".localized }
    public static var partialTripDistance: String { "partial_trip".localized }
    public static var toFinish: String { "to_finish".localized }
    public static var gpsOff: String { "gps_off".localized }
    public static var gpsNotAuthorizated: String { "gps_not_authorizated".localized }
    public static var magicButtonsConfiguration: String { "magic_buttons_configuration".localized }
    public static var gpsActivate: String { "gps_activate".localized }
    public static var gpsDisabled: String { "gps_disabled".localized }
    public static var notAvailable: String { "not_available".localized }
    public static var gridSelection: String { "grid_selection".localized }
    public static var importPagesButton: String { "import_pages_button".localized }
    public static var importImagesButton: String { "import_images_button".localized }
    public static var deselectAll: String { "deselect_all".localized }
    public static var selectImages: String { "select_images".localized }
    public static var selectPDF: String { "select_pdf".localized }
    public static var importTitle: String { "import_title".localized }
    public static var importImagesTitle: String { "import_images_title".localized }
    public static var selectAll: String { "select_all".localized }
    public static var end: String { "end".localized }
    public static var selectStartingPage: String { "select_starting_page".localized }
    public static var fromPage: String { "from_page".localized }
    public static var importEnd: String { "import_end".localized }
    public static var importStart: String { "import_start".localized }
    public static var importFromPageTitle: String { "import_from_page_title".localized }
    public static var cpoyFromPageTitle: String { "copy_from_page_title".localized }

    // MARK: - SETTINGS NOTES
    public static var saveSettings: String { "save_settings".localized }
    public static var globalSettings: String { "global_settings".localized }
    public static var notebookSettings: String { "notebook_settings".localized }
    public static var restoreDefault: String { "restore_default".localized }
    public static var saveTemplateSettings: String { "save_template_settings".localized }
    public static var orientation: String { "orientation".localized }
    public static var portrait: String { "portrait".localized }
    public static var landscape: String { "landscape".localized }
    public static var passPages: String { "pass_pages".localized }
    public static var fullPage: String { "full_page".localized }
    public static var roll: String { "roll".localized }
    public static var backgroundColor: String { "background_color".localized }
    public static var lines: String { "lines".localized }
    public static var color: String { "color".localized }
    public static var intensity: String { "intensity".localized }
    public static var width: String { "width".localized }
    public static var readingLine: String { "reading_line".localized }
    public static var grid: String { "grid".localized }
    public static var page_numbers: String { "page_numbers".localized }
    public static var counter: String { "counter".localized }
    public static var foward: String { "foward".localized }
    public static var backward: String { "backward".localized }
    public static var eraser: String { "eraser".localized }
    public static var pixel: String { "pixel".localized }
    public static var stroke: String { "stroke".localized }
    public static var preview: String { "preview".localized }
    public static var changeColor: String { "change_color".localized }
    public static var settingsNamePlaceholder: String { "settings_name_placeholder".localized }
    public static var pages: String { "pages".localized }
    public static var alignmentBottomTrailling: String { "alignment_bottom_trailling".localized }
    public static var alignmentBottomLeading: String { "alignment_bottom_leading".localized }
    public static var alignmentTopTrailling: String { "alignment_top_trailling".localized }
    public static var alignmentTopLeading: String { "alignment_top_leading".localized }
    public static var size: String { "size".localized }
    public static var toolsConfiguator: String { "tools_configurator".localized }
    public static var selectTool: String { "select_tool".localized }
    public static var magicButtonEditor: String { "magic_button_editor".localized }
    public static var pen: String { "pen".localized }
    public static var marker: String { "marker".localized }
    public static var corrector: String { "corrector".localized }
    public static var icons: String { "icons".localized }
    public static var lasso: String { "lasso".localized }
    public static var lineWidth: String { "lineWidth".localized }
    public static var km: String { "km".localized }
    public static var mile: String { "mile".localized }
    public static var distanceUnits: String { "distance_units".localized }
    public static var deleted: String { "deleted".localized }
    public static var archiveDeleteOn: String { "archive_delete_on".localized }
    public static var back: String { "back".localized }
    public static var splitDescription: String { "split_description".localized }
    public static var releaseBuildVersion: String { "release_build_version".localized }
    
    // MARK: - Alerts & Warnings
    public static var alertTitle: String { "alert_title".localized }
    public static var deleteOnlyPageWarning: String { "delete_only_page_warning".localized }

    // MARK: - Banner Messages
    public static var msgGpsAuthorization: String { "msg_gps_authorization".localized }
    public static var msgMagicButtonsEmpty: String { "msg_magic_buttons_empty".localized }
    public static var msgGpsLocalization: String { "msg_gps_localization".localized }
    public static var msgGpsLocalizationStopped: String { "msg_gps_localization_stopped".localized }
    public static var msgSettingsNotAvailable: String { "msg_settings_not_available".localized }
    public static var msgInvalidDataTitle: String { "msg_invalid_data_title".localized }
    public static var msgInvalidData: String { "msg_invalid_data".localized }
    public static var msgExportPdfTitle: String { "msg_export_pdf_title".localized }
    public static var msgCreateDocumentTitle: String { "msg_create_document_title".localized }
    public static var msgCreateDocumentError: String { "msg_create_document_error".localized }
    public static var msgExportDocumentTitle: String { "msg_export_document_title".localized }
    public static var msgExportDocumentSucces: String { "msg_export_document_success".localized }
    public static var msgExportDocumentErrorData: String { "msg_export_document_error_data".localized }
    public static var msgExportDocumentErrorFilename: String { "msg_export_document_error_filename".localized }
    public static var msgExportDocumentOrientationWarning: String { "msg_export_document_orientation_warning_data".localized }
    public static var msgImportPagesOrientationWarning: String { "msg_import_pages_orientation_warning_data".localized }
    public static var msgImportPagesFromOrientationWarning: String { "msg_import_pages_from_orientation_warning_data".localized }
    public static var msgImportImagesOrientationWarning: String { "msg_import_images_orientation_warning_data".localized }
    public static var msgZoomOrientationWarning: String { "msg_zoom_orientation_warning_data".localized }
    public static var msgZoomAlertWarning: String { "msg_zoom_alert_warning_data".localized }
    public static var msgPurchaseSubscriptionError: String { "msg_purchase_subscription_error_data".localized }
    public static var msgExportDocumentError: String { "msg_export_document_error".localized }
    public static var msgSaveDocumentTitle: String { "msg_save_document_title".localized }
    public static var msgSaveDocumentSuccess: String { "msg_save_document_success".localized }
    public static var msgSaveDocumentErrorData: String { "msg_save_document_error_data".localized }
    public static var msgSaveDocumentErrorDuplicate: String { "msg_save_document_error_duplicate".localized }
    public static var msgSaveDocumentErrorFields: String { "msg_save_document_error_fields".localized }
    public static var msgSettingsRestoreTitle: String { "msg_settings_restore_title".localized }
    public static var msgSettingsRestoreError: String { "msg_settings_restore_error".localized }
    public static var msgSettingsRestoreSuccess: String { "msg_settings_restore_success".localized }
    public static var msgSettingsSaveTitle: String { "msg_settings_save_title".localized }
    public static var msgSettingsSaveSuccess: String { "msg_settings_save_success".localized }
    public static var msgSettingsSaveErrorFields: String { "msg_settings_save_error_fields".localized }
    public static var msgSettingsSaveErrorName: String { "msg_settings_save_error_settings_name".localized }
    public static var msgSettingsTemplatesDeleteTitle: String { "msg_settings_templates_delete_title".localized }
    public static var msgSettingsTemplatesDeleteSuccess: String { "msg_settings_templates_delete_success".localized }
    public static var msgSettingsTemplatesDeleteError: String { "msg_settings_templates_delete_error".localized }
    public static var msgCodriverProfileTitle: String { "msg_codriver_profile_title".localized }
    public static var msgCodriverProfileSuccess: String { "msg_codriver_profile_success".localized }
    public static var msgCodriverProfileError: String { "msg_codriver_profile_error".localized }
    public static var msgFoldersArchiveDuplicate: String { "msg_folders_archive_duplicate".localized }
    public static var msgFoldersImportTitle: String { "msg_folders_import_title".localized }
    public static var msgFoldersImportSuccess: String { "msg_folders_import_success".localized }
    public static var msgFoldersImportError: String { "msg_folders_import_error".localized }
    public static var msgFoldersNewDocumentTitle: String { "msg_folders_new_document_title".localized }
    public static var msgFoldersNewDocumentError: String { "msg_folders_new_document_error".localized }
    public static var msgFoldersLoadDocumentTitle: String { "msg_folders_load_document_title".localized }
    public static var msgFoldersLoadDocumentError: String { "msg_folders_load_document_error".localized }
    public static var msgFoldersCopyTitle: String { "msg_folders_copy_title".localized }
    public static var msgFoldersCopySuccess: String { "msg_folders_copy_success".localized }
    public static var msgFoldersCopyError: String { "msg_folders_copy_error".localized }
    public static var msgFoldersMoveTitle: String { "msg_folders_move_title".localized }
    public static var msgFoldersMoveSuccess: String { "msg_folders_move_success".localized }
    public static var msgFoldersMoveError: String { "msg_folders_move_error".localized }
    public static var msgFoldersRenameTitle: String { "msg_folders_rename_title".localized }
    public static var msgFoldersRenameSuccess: String { "msg_folders_rename_success".localized }
    public static var msgFoldersRenameError: String { "msg_folders_rename_error".localized }
    public static var msgFoldersDeleteFolderTitle: String { "msg_folders_delete_folder_title".localized }
    public static var msgFoldersDeleteFolderSuccess: String { "msg_folders_delete_folder_success".localized }
    public static var msgFoldersDeleteFolderError: String { "msg_folders_delete_folder_error".localized }
    public static var msgFoldersDeleteFileTitle: String { "msg_folders_delete_file_title".localized }
    public static var msgFoldersDeleteFileSuccess: String { "msg_folders_delete_file_success".localized }
    public static var msgFoldersDeleteFileError: String { "msg_folders_delete_file_error".localized }
    public static var msgPageViewImportSuccess: String { "msg_page_view_import_success".localized }
    public static var msgTrashRestoreSuccess: String { "msg_trash_restore_success".localized }
    public static var msgDeleteFolderTitle: String { "msg_delete_folder_title".localized }
    public static var msgDeleteFolderError: String { "msg_delete_folder_error".localized }
    
    // MARK: - Alert messages
    public static var msgContinueSave: String { "msg_continue_save".localized }
    public static var titleSelectStartTime: String { "title_select_start_time".localized }
    public static var msgNotesExit: String { "msg_notes_exit".localized }
    public static var msgRemoveAllActiveDocuments: String { "msg_remove_all_active_documents".localized }
    public static var foldersPopupCopyFolderTitle: String { "folders_popup_copy_folder_title".localized }
    public static var foldersPopupCopyFileTitle: String { "folders_popup_copy_file_title".localized }
    public static var foldersPopupMoveFolderTitle: String { "folders_popup_move_folder_title".localized }
    public static var foldersPopupMoveFileTitle: String { "folders_popup_move_file_title".localized }
    public static var foldersPopupImportTitle: String { "folders_popup_import_title".localized }
    public static var msgEmptyTrash: String { "msg_empty_trash".localized }

    // MARK: - Languages
    public static var languageSpanish: String { "language_spanish".localized }
    public static var languageEnglish: String { "language_english".localized }
    public static var languageFrench: String { "language_french".localized }

    // MARK: - Documents Folder name
    public static var rallyFolderRoadbooks: String { "rally_folder_roadbooks".localized }
    public static var rallyFolderPacenotes: String { "rally_folder_pacenotes".localized }
    public static var rallyFolderNotice: String { "rally_folder_notice".localized }
    public static var personalDocsFolderCodriver: String { "personal_docs_folder_codriver".localized }
    public static var personalDocsFolderDriver: String { "personal_docs_folder_driver".localized }
    public static var personalDocsFolderCar: String { "personal_docs_folder_car".localized }
    public static var personalDocsFolderCalendar: String { "personal_docs_folder_calendar".localized }
    public static var personalDocsFolderRegulations: String { "personal_docs_folder_regulations".localized }
    
    // MARK: - Subscriptions Banner
    public static var subscriptionTitle: String { "subscription_title".localized }

    public static var subscriptionFeatureTitle: String { "subscription_feature_title".localized }

    public static var subscriptionFeature1: String { "subscription_feature_1".localized }
    public static var subscriptionFeature2: String { "subscription_feature_2".localized }
    public static var subscriptionFeature3: String { "subscription_feature_3".localized }
    public static var subscriptionFeature4: String { "subscription_feature_4".localized }
    public static var subscriptionFeature5: String { "subscription_feature_5".localized }
    
    // MARK: - Cloud Messages
    public static var cloudNotAvailableAlert: String { "cloud_not_available".localized }
    
    // MARK: - Tutorial
    public static var tutorialTitle: String { "tutorial_title".localized }
    public static var tutorialDetail: String { "tutorial_detail".localized }
    public static var tutorialActionButton: String { "tutorial_action_button".localized }
    public static var tutorialCancelActionButton: String { "tutorial_cancel_action_button".localized }
    public static var tutorialYoutubeActionButton: String { "tutorial_youtube_action_button".localized }
    
    // MARK: - Control Version
    public static var controlVersionAlertTitle: String { "control_version_alert_title".localized }
    public static var controlVersionAlertMessage: String { "control_version_alert_message".localized }
    public static var controlVersionAlertNotNowButton: String { "control_version_alert_not_now_button".localized }
    public static var controlVersionAlertUpdateButton: String { "control_version_alert_update_button".localized }
}

// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

extension Image {
    static var sampleImageCodriver: Image { Image("sample_img_codriver") }

    static var iconAppLogo: Image { Image("ic_application_logo") }
    static var iconfolder: Image { Image("ic_folder") }
    static var iconMore: Image { Image("ic_more") }
    static var iconChampionshipTrophy: Image { Image("ic_championship_trophy") }
    static var iconFolderRemove: Image { Image("ic_folder_remove") }
    static var iconTabbarHome: Image { Image("ic_tabbar_home") }
    static var iconTabbarDocuments: Image { Image("ic_tabbar_documents") }
    static var iconTabbarTemplates: Image { Image("ic_tabbar_templates") }
    static var iconTabbarRegulations: Image { Image("ic_tabbar_regulations") }
    static var iconTabbarCalendar: Image { Image("ic_tabbar_calendar") }
    static var iconTabbarSettings: Image { Image("ic_tabbar_settings") }
    static var iconNotesPencil: Image { Image("ic_notes_pencil") }
    static var iconNotesPencilStroke: Image { Image("ic_notes_pencil_stroke") }
    static var iconNotesBars: Image { Image("ic_notes_bars") }
    static var iconNotesMarker: Image { Image("ic_notes_marker") }
    static var iconNotesMarkerStroke: Image { Image("ic_notes_marker_stroke") }
    static var iconNotesCorrector: Image { Image("ic_notes_corrector") }
    static var iconNotesCorrectorStroke: Image { Image("ic_notes_corrector_stroke") }
    static var iconNotesEraser: Image { Image("ic_notes_eraser") }
    static var iconNotesColor: Image { Image("ic_notes_color") }
    static var iconNotesSelection: Image { Image("ic_notes_selection") }
    static var iconNotesUndo: Image { Image("ic_notes_undo") }
    static var iconNotesRedo: Image { Image("ic_notes_redo") }
    static var iconNotesPages: Image { Image("ic_notes_pages") }
    static var iconNotesGPS: Image { Image("ic_notes_gps") }
    static var iconNotesMagicButtons: Image { Image("ic_notes_magic_buttons") }
    static var iconNotesChrono: Image { Image("ic_notes_chrono") }
    static var iconNotesChronoDark: Image { Image("ic_notes_chrono_dark") }
    static var iconNotesTrash: Image { Image("ic_notes_trash") }
    static var iconSettings: Image { Image("ic_notes_settings") }
    static var iconCopyTemplate:  Image { Image("ic_copy_template") }
    static var iconRestoreArchive:  Image { Image("ic_restore_archive") }
    static var iconBack: Image { Image("ic_back") }
    static var iconDots: Image { Image("ic_dots") }
    static var iconAdd: Image { Image("ic_notes_add") }
    static var iconChrono: Image { Image("ic_chrono") }
    static var iconChronoFill: Image { Image("ic_chrono_fill") }
    static var imageLogo: Image { Image("img_logo") }
    static var imageLogoColor: Image { Image("img_logo_color") }
    static var imageLogoWhite: Image { Image("img_logo_white") }
    static var imageSplashBack: Image { Image("img_splash_back") }
    static var imageHomeBack: Image { Image("img_home_back") }
    static var imageRallySticker: Image { Image("img_rally_sticker") }
    static var imageRallyStickerEmpty: Image { Image("img_rally_sticker_empty") }
    static var imageSuscriptionHeaderBackground: Image { Image("img_suscription_header_background") }
    static var imageSuscriptionFeatures: Image { Image("img_suscription_features") }
    static var iconToolsSelector: Image { Image("ic_tools_selector") }
    static var iconStart: Image { Image("ic_start") }
    static var iconLights: Image { Image("ic_lights") }
    static var iconEdit: Image { Image("ic_edit") }
    static var iconDocumentsFolder: Image { Image("ic_documents_folder") }
    static var iconDocumentsFileRCN: Image { Image("ic_documents_file_rcn") }
    static var iconDocumentsFilePDF: Image { Image("ic_documents_file_pdf") }
    static var iconDocumentsFileImage: Image { Image("ic_documents_file_image") }
    static var iconDocumentsFileAudio: Image { Image("ic_documents_file_audio") }
    static var iconDocumentsFileVideo: Image { Image("ic_documents_file_video") }
    static var iconDocumentsFileUnknown: Image { Image("ic_documents_file_unknown") }
    static var iconNavigationNext: Image { Image("ic_navigation_next") }
    static var iconClose: Image { Image("ic_close") }
    static var iconPicker: Image { Image("ic_picker") }
    static var iconSearch: Image { Image(systemName: "magnifyingglass") }
    static var iconSend: Image { Image(systemName: "paperplane") }
    static var iconCheckNO: Image { Image("ic_check_no") }
    static var iconCheckYES: Image { Image("ic_check_yes") }
    static var iconChangeColor: Image { Image("ic_change_color") }
    static var iconIconodropdown : Image { Image("ic_icono_dropdown") }
    static var iconPixelTrazoCorrector : Image { Image("ic_pixel_trazo_corrector") }
    static var iconTimeSplit : Image { Image("ic_time_split") }
    
    // MARK: - icono dropdown icons:
    static var iconHome : Image { Image("ic_home") }
    static var iconRoadBend : Image { Image("ic_road_bend") }
    static var iconTrianglarRoad : Image { Image("ic_triangular_road") }
    static var iconRoundRoad : Image { Image("ic_round_road") }
    static var iconTree : Image { Image("ic_tree") }
    static var iconPowerCable : Image { Image("ic_power_cable") }
    static var iconUtilityPole : Image { Image("ic_utility_pole") }
    static var iconBridge : Image { Image("ic_bridge") }
    static var iconElectricPlug : Image { Image("ic_electric_plug") }
    
    // MARK: - Flags:
    static var flagSpanish: Image { Image("flag_spanish") }
    static var flagEnglish: Image { Image("flag_english") }
    static var flagFrench: Image { Image("flag_french") }

    public func blending(color: Color) -> some View {
        modifier(ColorBlended(color: color))
    }
}

public struct ColorBlended: ViewModifier {
    fileprivate var color: Color

    public func body(content: Content) -> some View {
        VStack {
            ZStack {
                content
                color.blendMode(.sourceAtop)
            }
            .drawingGroup(opaque: false)
        }
    }
}

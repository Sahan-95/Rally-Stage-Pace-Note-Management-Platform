// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation

struct DocumentData: Codable, Equatable {
    var id: UUID = UUID()
    var version: String? = nil
    var creationDate: Date?
    var modificationDate: Date?
    var fileUrl: URL?
    var stageData: StageData
    var noteData: NoteData?
    var settingsData: SettingsData?

    var filename: String? {
        stageData.name
    }
        
    var filenameWithStage: String? {
        let stageNum = stageData.coverData?.stageRuns.compactMap {
            $0.num
        }.joined(separator: "_") ?? ""
        
        if stageNum.isEmpty {
            return stageData.name ?? ""
        } else {
            return stageNum + " - " + (stageData.name ?? "")
        }
    }

    static func == (lhs: DocumentData, rhs: DocumentData) -> Bool {
        lhs.id == rhs.id &&
        lhs.version == rhs.version &&
        lhs.creationDate == rhs.creationDate &&
        lhs.modificationDate == rhs.modificationDate &&
        lhs.fileUrl == rhs.fileUrl &&
        lhs.stageData == rhs.stageData &&
        lhs.noteData?.splits == rhs.noteData?.splits
    }
}

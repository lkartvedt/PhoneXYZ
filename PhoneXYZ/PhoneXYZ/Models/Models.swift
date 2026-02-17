//
//  NumverifyResult.swift
//  PhoneXYZ
//
//  Created by Lindsey Kartvedt on 2/16/26.
//

import Foundation
import SwiftData

struct NumverifyResult: Codable, Equatable {
    let valid: Bool?
    let number: String?
    let local_format: String?
    let international_format: String?
    let country_prefix: String?
    let country_code: String?
    let country_name: String?
    let location: String?
    let carrier: String?
    let line_type: String?
}

struct ScamReport: Codable, Equatable {
    var userPhoneNumber: String = ""
    var calledFromNumber: String = ""
    var receivedAt: Date = Date()
    var wasRobocallOrRecorded: Bool = false
    var contactMethod: ContactMethod = .phoneCall
    var notes: String = ""

    enum ContactMethod: String, CaseIterable, Codable {
        case phoneCall = "Phone Call"
        case textMessage = "Text Message"
    }
}

@Model
final class ScamReportRecord {
    var id: UUID
    var calledFromNumber: String
    var receivedAt: Date
    var wasRobocallOrRecorded: Bool
    var contactMethodRaw: String
    var notes: String
    var createdAt: Date

    init(calledFromNumber: String,
         receivedAt: Date,
         wasRobocallOrRecorded: Bool,
         contactMethodRaw: String,
         notes: String) {
        self.id = UUID()
        self.calledFromNumber = calledFromNumber
        self.receivedAt = receivedAt
        self.wasRobocallOrRecorded = wasRobocallOrRecorded
        self.contactMethodRaw = contactMethodRaw
        self.notes = notes
        self.createdAt = Date()
    }
}

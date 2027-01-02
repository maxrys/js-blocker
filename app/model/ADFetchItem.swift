
/* ################################################################## */
/* ### Copyright © 2024—2027 Maxim Rysevets. All rights reserved. ### */
/* ################################################################## */

import Foundation

struct ADFetchItem: Equatable {

    let name: DomainName
    let nameDecoded: DomainName
    let type: String
    let createdAt: Int64
    let expiresAt: Int64

    static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.name == rhs.name
    }

    init(
        name: DomainName,
        nameDecoded: DomainName,
        type: String,
        createdAt: Int64,
        expiresAt: Int64
    ) {
        self.name        = name
        self.nameDecoded = nameDecoded
        self.type        = type
        self.createdAt   = createdAt
        self.expiresAt   = expiresAt
    }

    init(modelItem: AllowedDomains) {
        self.name        = modelItem.name
        self.nameDecoded = modelItem.nameDecoded
        self.type        = modelItem.type
        self.createdAt   = modelItem.createdAt
        self.expiresAt   = modelItem.expiresAt
    }

    public var strictJSON: String {
        "{" +
            "\"name\":\"\(self.name.JSONEscaped())\"," +
            "\"type\":\"\(self.type)\"," +
            "\"createdAt\":\(self.createdAt)," +
            "\"expiresAt\":\(self.expiresAt)" +
        "}"
    }

}

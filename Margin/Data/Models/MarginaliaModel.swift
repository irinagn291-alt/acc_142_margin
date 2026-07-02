import Foundation
import SwiftData

@Model
final class MarginaliaModel {
    @Attribute(.unique) var id: UUID
    var bookID: UUID
    var text: String
    var page: Int?
    var dateCreated: Date

    init(id: UUID, bookID: UUID, text: String, page: Int?, dateCreated: Date) {
        self.id = id
        self.bookID = bookID
        self.text = text
        self.page = page
        self.dateCreated = dateCreated
    }
}

extension MarginaliaModel {
    var asEntity: Marginalia {
        Marginalia(id: id, bookID: bookID, text: text, page: page, dateCreated: dateCreated)
    }

    func update(from marginalia: Marginalia) {
        text = marginalia.text
        page = marginalia.page
        dateCreated = marginalia.dateCreated
    }
}

extension Marginalia {
    var asModel: MarginaliaModel {
        MarginaliaModel(id: id, bookID: bookID, text: text, page: page, dateCreated: dateCreated)
    }
}

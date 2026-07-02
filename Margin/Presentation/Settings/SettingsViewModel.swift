import Foundation
import Observation

@MainActor
@Observable
final class SettingsViewModel {
    var exportText: String?
    var isExporting = false
    var errorMessage: String?
    var didReset = false

    private let bookRepository: BookRepository
    private let marginaliaRepository: MarginaliaRepository

    init(bookRepository: BookRepository, marginaliaRepository: MarginaliaRepository) {
        self.bookRepository = bookRepository
        self.marginaliaRepository = marginaliaRepository
    }

    /// Notes are always exportable as plain text — "no lock-in", per the spec.
    func exportQuotes() async {
        isExporting = true
        defer { isExporting = false }
        do {
            let books = try await bookRepository.fetchAll()
            let booksByID = Dictionary(uniqueKeysWithValues: books.map { ($0.id, $0) })
            let notes = try await marginaliaRepository.fetchAll()
                .sorted { $0.dateCreated < $1.dateCreated }

            guard !notes.isEmpty else {
                errorMessage = "No thoughts to export yet."
                return
            }

            let lines = notes.compactMap { note -> String? in
                guard let book = booksByID[note.bookID] else { return nil }
                let pageSuffix = note.page.map { " (p. \($0))" } ?? ""
                return "\(book.title) — \(book.author)\n\"\(note.text)\"\(pageSuffix)"
            }
            exportText = lines.joined(separator: "\n\n")
        } catch {
            errorMessage = "Couldn't prepare the export."
        }
    }

    func resetAllData() async {
        do {
            for note in try await marginaliaRepository.fetchAll() {
                try await marginaliaRepository.delete(bookID: note.bookID)
            }
            for book in try await bookRepository.fetchAll() {
                try await bookRepository.delete(id: book.id)
            }
            didReset = true
        } catch {
            errorMessage = "Couldn't reset the data."
        }
    }
}

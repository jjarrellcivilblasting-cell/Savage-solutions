import Foundation

struct DailyReport: Equatable {
    var project = ""
    var trade = ""
    var date = Date()
    var work = ""
    var equipment = ""
    var safety = ""
    var delays = ""
    var tomorrow = ""

    private func clean(_ value: String) -> String {
        value.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var ready: Bool { !clean(project).isEmpty && !clean(trade).isEmpty && !clean(work).isEmpty }

    func text(spanish: Bool, photoCount: Int) -> String {
        func row(_ en: String, _ es: String, _ value: String) -> String {
            let value = clean(value)
            return (spanish ? es : en) + "\n" + (value.isEmpty ? (spanish ? "No registrado" : "Not recorded") : value)
        }
        let dateText = date.formatted(date: .abbreviated, time: .omitted)
        return [
            spanish ? "Savage Solutions — Informe diario" : "Savage Solutions — Daily report",
            row("Project", "Proyecto", project),
            row("Trade", "Oficio", trade),
            row("Report date", "Fecha del informe", dateText),
            row("Work performed", "Trabajo realizado", work),
            row("Equipment", "Equipo", equipment),
            row("Safety observations", "Observaciones de seguridad", safety),
            row("Delays", "Demoras", delays),
            row("Next shift", "Próximo turno", tomorrow),
            row("Photo attachments", "Fotos adjuntas", String(photoCount))
        ].joined(separator: "\n\n")
    }
}

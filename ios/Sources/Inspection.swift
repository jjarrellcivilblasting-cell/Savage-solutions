import Foundation

enum InspectionItem: String, Codable, CaseIterable, Identifiable {
    case fluidLeaks, tiresTracks, controls, guards, alarms, brakes
    var id: String { rawValue }
    func title(_ spanish: Bool) -> String {
        switch self {
        case .fluidLeaks: return spanish ? "Fugas de fluidos" : "Fluid leaks"
        case .tiresTracks: return spanish ? "Neumáticos / orugas" : "Tires / tracks"
        case .controls: return spanish ? "Controles" : "Controls"
        case .guards: return spanish ? "Protectores y dispositivos de seguridad" : "Guards and safety devices"
        case .alarms: return spanish ? "Alarmas y luces" : "Alarms and lights"
        case .brakes: return spanish ? "Frenos" : "Brakes"
        }
    }
}

enum CheckResult: String, Codable, CaseIterable, Identifiable {
    case unchecked, satisfactory, defect, notApplicable
    var id: String { rawValue }
    func title(_ spanish: Bool) -> String {
        switch self {
        case .unchecked: return spanish ? "Sin revisar" : "Not checked"
        case .satisfactory: return spanish ? "Sin defecto observado" : "No defect observed"
        case .defect: return spanish ? "Defecto" : "Defect"
        case .notApplicable: return spanish ? "No aplica" : "Not applicable"
        }
    }
}

struct Inspection: Codable, Identifiable {
    var id = UUID()
    var timestamp = Date()
    var equipment: String
    var operatorName: String
    var rentalCompany: String
    var site: String
    var checks: [InspectionItem: CheckResult]
    var notes: String
    var hasDefect: Bool { checks.values.contains(.defect) }
    var complete: Bool {
        !equipment.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !operatorName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        InspectionItem.allCases.allSatisfy { (checks[$0] ?? .unchecked) != .unchecked } &&
        (!hasDefect || !notes.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
    }
    func report(spanish: Bool) -> String {
        let status = hasDefect
            ? (spanish ? "DEFECTO: No operar hasta revisión autorizada." : "DEFECT: Do not operate pending authorized review.")
            : (spanish ? "Sin defectos declarados; no constituye autorización de uso." : "No defects reported; not an authorization to operate.")
        let rows = InspectionItem.allCases.map { "\($0.title(spanish)): \((checks[$0] ?? .unchecked).title(spanish))" }
        let date = ISO8601DateFormatter().string(from: timestamp)
        return ([
            "Savage Solutions — " + (spanish ? "Inspección" : "Inspection"),
            "ID: \(id.uuidString)", "UTC: \(date)", status,
            (spanish ? "Equipo: " : "Equipment: ") + equipment,
            (spanish ? "Operador: " : "Operator: ") + operatorName,
            (spanish ? "Obra: " : "Site: ") + site,
            (spanish ? "Empresa de alquiler: " : "Rental company: ") + rentalCompany
        ] + rows + [(spanish ? "Notas: " : "Notes: ") + notes,
            spanish ? "Envío manual; recepción y suspensión de cobros no confirmadas." : "Manual sharing only; receipt and rental billing suspension not confirmed."]).joined(separator: "\n")
    }
}

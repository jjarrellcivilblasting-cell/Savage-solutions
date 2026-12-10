import SwiftUI
import Foundation

@main
struct SavageSolutionsApp: App {
    @AppStorage("pilotSpanish") private var spanish = false
    var body: some Scene {
        WindowGroup {
            TabView {
                DailyReportView().tabItem {
                    Label(spanish ? "Informe" : "Report", systemImage: "doc.text")
                }
                MorningMeetingView().tabItem {
                    Label(spanish ? "Reunión" : "Meeting", systemImage: "person.3")
                }
                FieldPilotView().tabItem {
                    Label(spanish ? "Inspección" : "Inspection", systemImage: "checklist")
                }
            }
        }
    }
}

struct FieldPilotView: View {
    @AppStorage("pilotSpanish") private var spanish = false
    @State private var equipment = ""
    @State private var operatorName = ""
    @State private var site = ""
    @State private var rentalCompany = ""
    @State private var notes = ""
    @State private var checks: [InspectionItem: CheckResult] = [:]
    @State private var records: [Inspection] = []
    @State private var error: String?
    @State private var storageOK = false
    @State private var showSaved = false

    private func t(_ english: String, _ spanishText: String) -> String {
        spanish ? spanishText : english
    }
    private var draft: Inspection {
        Inspection(equipment: equipment, operatorName: operatorName,
                   rentalCompany: rentalCompany, site: site, checks: checks, notes: notes)
    }
    private func storageURL() throws -> URL {
        let directory = try FileManager.default.url(for: .applicationSupportDirectory, in: .userDomainMask, appropriateFor: nil, create: true)
        return directory.appendingPathComponent("inspections.json")
    }
    private func load() {
        do {
            let url = try storageURL()
            if FileManager.default.fileExists(atPath: url.path) {
                records = try JSONDecoder().decode([Inspection].self, from: Data(contentsOf: url))
            }
            storageOK = true
        } catch {
            storageOK = false
            self.error = t("Could not read saved inspections. Saving is disabled to protect existing records.", "No se pudieron leer las inspecciones. Se desactivó el guardado para proteger los registros.")
        }
    }
    private func persist(_ updated: [Inspection]) throws {
        let data = try JSONEncoder().encode(updated)
        try data.write(to: storageURL(), options: [.atomic, .completeFileProtection])
        records = updated
    }
    private func save() {
        let record = draft
        guard record.complete, storageOK else { return }
        do {
            try persist([record] + records)
            equipment = ""; operatorName = ""; site = ""; rentalCompany = ""; notes = ""; checks = [:]
            showSaved = true
        } catch {
            self.error = t("Inspection was not saved. Your draft is still here.", "No se guardó la inspección. El borrador sigue aquí.")
        }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker(t("Language", "Idioma"), selection: $spanish) {
                        Text("English").tag(false)
                        Text("Español").tag(true)
                    }.pickerStyle(.segmented)
                    Text(t("Field pilot · Local records only", "Piloto de campo · Registros locales")).foregroundStyle(.secondary)
                    Text(t("Use the employer-approved, equipment-specific checklist. This prototype does not replace it or authorize operation.", "Use la lista de verificación específica del equipo aprobada por el empleador. Este prototipo no la sustituye ni autoriza operar.")).font(.footnote)
                }
                Section(t("Equipment details", "Datos del equipo")) {
                    TextField(t("Equipment ID (required)", "Identificación del equipo (obligatoria)"), text: $equipment)
                    TextField(t("Operator (required)", "Operador (obligatorio)"), text: $operatorName)
                    TextField(t("Jobsite", "Obra"), text: $site)
                    TextField(t("Rental company", "Empresa de alquiler"), text: $rentalCompany)
                }
                Section(t("Pre-shift inspection", "Inspección antes del turno")) {
                    ForEach(InspectionItem.allCases) { item in
                        Picker(item.title(spanish), selection: Binding(
                            get: { checks[item] ?? .unchecked },
                            set: { checks[item] = $0 }
                        )) {
                            ForEach(CheckResult.allCases) { result in
                                Text(result.title(spanish)).tag(result)
                            }
                        }
                    }
                    TextField(t("Notes (required for defects)", "Notas (obligatorias si hay defectos)"), text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                    if draft.hasDefect {
                        Label(t("Defect reported. Do not operate pending authorized review.", "Defecto reportado. No operar hasta revisión autorizada."), systemImage: "exclamationmark.triangle.fill")
                            .foregroundStyle(.red)
                    }
                    Button(t("Save inspection on this device", "Guardar inspección en este dispositivo"), action: save)
                        .disabled(!draft.complete || !storageOK)
                }
                Section(t("Saved reports", "Informes guardados")) {
                    if records.isEmpty {
                        Text(t("No saved inspections", "No hay inspecciones guardadas")).foregroundStyle(.secondary)
                    }
                    ForEach(records) { record in
                        VStack(alignment: .leading, spacing: 8) {
                            Text(record.equipment).font(.headline)
                            Text(record.timestamp.formatted(date: .abbreviated, time: .shortened)).font(.caption)
                            Text(record.hasDefect ? t("Defect — do not operate", "Defecto — no operar") : t("No defects reported", "Sin defectos declarados"))
                                .foregroundStyle(record.hasDefect ? Color.red : Color.secondary)
                            ShareLink(item: record.report(spanish: spanish)) {
                                Label(t("Share report manually", "Compartir informe manualmente"), systemImage: "square.and.arrow.up")
                            }
                        }
                    }
                    Text(t("Sharing does not confirm delivery or pause rental billing. Confirm with the rental company.", "Compartir no confirma la entrega ni suspende el cobro del alquiler. Confirme con la empresa de alquiler.")).font(.footnote)
                    if !records.isEmpty {
                        Button(t("Delete all local pilot records", "Borrar todos los registros locales"), role: .destructive) { showDelete = true }
                    }
                }
            }
            .navigationTitle("Savage Solutions")
            .onAppear(perform: load)
            .alert(t("Saved locally", "Guardado localmente"), isPresented: $showSaved) {
                Button("OK", role: .cancel) {}
            }
            .alert(t("Storage problem", "Problema de almacenamiento"), isPresented: Binding(get: { error != nil }, set: { if !$0 { error = nil } })) {
                Button("OK", role: .cancel) { error = nil }
            } message: { Text(error ?? "") }
            .confirmationDialog(t("Delete all local records?", "¿Borrar todos los registros locales?"), isPresented: $showDelete, titleVisibility: .visible) {
                Button(t("Delete", "Borrar"), role: .destructive) {
                    do { try persist([]) } catch { self.error = t("Deletion failed.", "No se pudieron borrar los registros.") }
                }
                Button(t("Cancel", "Cancelar"), role: .cancel) {}
            }
        }
    }
    @State private var showDelete = false
}

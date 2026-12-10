import SwiftUI
import PhotosUI
import UIKit
import ImageIO
import CoreText

struct DailyReportView: View {
    @AppStorage("pilotSpanish") private var spanish = false
    @State private var draft = DailyReport()
    @State private var selected: [PhotosPickerItem] = []
    @State private var photos: [UIImage] = []
    @State private var loading = false
    @State private var photoError = false
    @State private var approved = false
    @State private var shareURL: URL?
    @State private var error: String?
    @State private var showDictation = false
    private func t(_ en: String, _ es: String) -> String { spanish ? es : en }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Text(t("Local report prototype. Use fictional data and approved test photos only. Voice notes are transcribed locally; translation and cloud storage are not connected.", "Prototipo local. Use datos ficticios y fotos de prueba autorizadas. Las notas de voz se transcriben localmente; no hay traducción ni almacenamiento en la nube."))
                        .font(.footnote)
                    Picker(t("Language", "Idioma"), selection: $spanish) {
                        Text("English").tag(false)
                        Text("Español").tag(true)
                    }.pickerStyle(.segmented)
                    TextField(t("Project", "Proyecto"), text: $draft.project)
                    TextField(t("Trade / division", "Oficio / división"), text: $draft.trade)
                    DatePicker(t("Report date", "Fecha del informe"), selection: $draft.date, displayedComponents: .date)
                }
                Section(t("Daily notes", "Notas diarias")) {
                    Button { showDictation = true } label: { Label(t("Dictate work notes", "Dictar notas de trabajo"), systemImage: "mic") }
                    TextField(t("Work performed (required)", "Trabajo realizado (obligatorio)"), text: $draft.work, axis: .vertical)
                    TextField(t("Equipment and breakdowns", "Equipo y averías"), text: $draft.equipment, axis: .vertical)
                    TextField(t("Safety observations", "Observaciones de seguridad"), text: $draft.safety, axis: .vertical)
                    TextField(t("Delays", "Demoras"), text: $draft.delays, axis: .vertical)
                    TextField(t("Next shift", "Próximo turno"), text: $draft.tomorrow, axis: .vertical)
                }
                Section(t("Jobsite photos", "Fotos de la obra")) {
                    PhotosPicker(selection: $selected, maxSelectionCount: 25, matching: .images) {
                        Label(t("Choose up to 25 photos", "Elegir hasta 25 fotos"), systemImage: "photo.on.rectangle")
                    }
                    if loading { ProgressView(t("Loading photos", "Cargando fotos")) }
                    if photoError { Text(t("Some photos could not be loaded. Reselect before export.", "No se pudieron cargar algunas fotos. Vuelva a elegirlas antes de exportar.")).foregroundStyle(.red) }
                    ForEach(photos.indices, id: \.self) { index in
                        Image(uiImage: photos[index]).resizable().scaledToFit().frame(maxHeight: 140)
                            .accessibilityLabel(t("Report photo", "Foto del informe") + " " + String(index + 1))
                    }
                }
                Section(t("Review before sharing", "Revisar antes de compartir")) {
                    Text(draft.text(spanish: spanish, photoCount: photos.count)).textSelection(.enabled)
                    Toggle(t("I reviewed this report and photos", "Revisé este informe y las fotos"), isOn: $approved)
                        .disabled(!draft.ready || loading || photoError)
                    Button(t("Prepare PDF", "Preparar PDF"), action: export)
                        .disabled(!draft.ready || !approved || loading || photoError)
                    if let shareURL {
                        ShareLink(item: shareURL) {
                            Label(t("Share approved PDF manually", "Compartir PDF aprobado manualmente"), systemImage: "square.and.arrow.up")
                        }
                    }
                }
            }
            .navigationTitle(t("Daily report", "Informe diario"))
            .sheet(isPresented: $showDictation) {
                PilotDictationSheet { note in
                    draft.work += (draft.work.isEmpty ? "" : "\n") + note
                }
            }
            .onChange(of: draft) { _ in invalidate() }
            .onChange(of: spanish) { _ in invalidate() }
            .onChange(of: approved) { value in if !value { clearExport() } }
            .onChange(of: selected) { _ in
                invalidate()
                loading = true
                photoError = false
                photos = []
            }
            .task(id: selected) {
                let items = selected
                guard !items.isEmpty else { loading = false; return }
                var loaded: [UIImage] = []
                for item in items {
                    if Task.isCancelled { return }
                    if let data = try? await item.loadTransferable(type: Data.self),
                       data.count <= 30_000_000,
                       let source = CGImageSourceCreateWithData(data as CFData, nil),
                       let image = CGImageSourceCreateThumbnailAtIndex(source, 0, [
                        kCGImageSourceCreateThumbnailFromImageAlways: true,
                        kCGImageSourceCreateThumbnailWithTransform: true,
                        kCGImageSourceThumbnailMaxPixelSize: 1600
                       ] as CFDictionary) {
                        loaded.append(UIImage(cgImage: image))
                    }
                }
                guard !Task.isCancelled, items == selected else { return }
                photos = loaded
                photoError = loaded.count != items.count
                loading = false
                invalidate()
            }
            .alert(t("Export failed", "No se pudo exportar"), isPresented: Binding(get: { error != nil }, set: { if !$0 { error = nil } })) {
                Button("OK", role: .cancel) { error = nil }
            } message: { Text(error ?? "") }
        }
    }

    private func clearExport() {
        if let shareURL { try? FileManager.default.removeItem(at: shareURL) }
        shareURL = nil
    }
    private func invalidate() {
        approved = false
        clearExport()
    }
    private func export() {
        clearExport()
        do {
            let url = FileManager.default.temporaryDirectory.appendingPathComponent("Savage-Report-\(UUID().uuidString).pdf")
            let data = try DailyReportPDF.make(text: draft.text(spanish: spanish, photoCount: photos.count), photos: photos)
            try data.write(to: url, options: [.atomic, .completeFileProtection])
            shareURL = url
        } catch {
            self.error = t("Could not prepare the PDF.", "No se pudo preparar el PDF.")
        }
    }
}

enum DailyReportPDF {
    static func make(text: String, photos: [UIImage]) throws -> Data {
        let page = CGRect(x: 0, y: 0, width: 612, height: 792)
        let attributed = NSAttributedString(string: text, attributes: [.font: UIFont.systemFont(ofSize: 14), .foregroundColor: UIColor.black])
        let framesetter = CTFramesetterCreateWithAttributedString(attributed)
        var failed = false
        let data = UIGraphicsPDFRenderer(bounds: page).pdfData { renderer in
            var offset = 0
            while offset < attributed.length {
                renderer.beginPage()
                let cg = renderer.cgContext
                cg.saveGState()
                cg.translateBy(x: 0, y: page.height)
                cg.scaleBy(x: 1, y: -1)
                let path = CGPath(rect: CGRect(x: 42, y: 42, width: 528, height: 708), transform: nil)
                let frame = CTFramesetterCreateFrame(framesetter, CFRange(location: offset, length: 0), path, nil)
                CTFrameDraw(frame, cg)
                let length = CTFrameGetVisibleStringRange(frame).length
                cg.restoreGState()
                guard length > 0 else { failed = true; break }
                offset += length
            }
            for (index, image) in photos.enumerated() {
                renderer.beginPage()
                ("Photo / Foto \(index + 1)" as NSString).draw(at: CGPoint(x: 42, y: 42), withAttributes: [.font: UIFont.boldSystemFont(ofSize: 16), .foregroundColor: UIColor.black])
                let scale = min(528 / image.size.width, 660 / image.size.height)
                let size = CGSize(width: image.size.width * scale, height: image.size.height * scale)
                image.draw(in: CGRect(x: (page.width - size.width) / 2, y: 80, width: size.width, height: size.height))
            }
        }
        if failed { throw CocoaError(.fileWriteUnknown) }
        return data
    }
}

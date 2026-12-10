import SwiftUI

struct MorningMeetingView: View {
    @AppStorage("pilotSpanish") private var spanish = false
    @State private var project = ""
    @State private var transcript = ""
    @State private var assignments = ""
    @State private var showDictation = false
    @State private var approved = false

    private func t(_ en: String, _ es: String) -> String { spanish ? es : en }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Text(t("Pilot: tell everyone before recording and obtain their consent. Record short sections in one language at a time. No speaker identification or automatic task assignment is connected.", "Piloto: avise a todos antes de grabar y obtenga su consentimiento. Grabe secciones cortas en un idioma a la vez. No hay identificación de hablantes ni asignación automática."))
                        .font(.footnote)
                    TextField(t("Project", "Proyecto"), text: $project)
                }
                Section(t("Meeting capture", "Captura de reunión")) {
                    Button { showDictation = true } label: {
                        Label(t("Record meeting segment", "Grabar segmento"), systemImage: "mic")
                    }
                    TextEditor(text: $transcript).frame(minHeight: 150)
                }
                Section(t("Review task assignments", "Revisar asignaciones")) {
                    Text(t("Enter each employee, task and priority after reviewing the transcript.", "Ingrese cada trabajador, tarea y prioridad después de revisar la transcripción.")).font(.footnote)
                    TextEditor(text: $assignments).frame(minHeight: 120)
                    Toggle(t("I reviewed the assignments", "Revisé las asignaciones"), isOn: $approved)
                        .disabled(project.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || assignments.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    if approved {
                        ShareLink(item: project + "\n\n" + assignments) {
                            Label(t("Share approved assignments manually", "Compartir asignaciones manualmente"), systemImage: "square.and.arrow.up")
                        }
                    }
                    Text(t("Sharing is manual; employee notifications are not connected.", "El envío es manual; las notificaciones a empleados no están conectadas.")).font(.footnote)
                }
            }
            .navigationTitle(t("Morning meeting", "Reunión matutina"))
            .sheet(isPresented: $showDictation) {
                PilotDictationSheet { note in
                    transcript += (transcript.isEmpty ? "" : "\n") + note
                }
            }
            .onChange(of: project) { _ in approved = false }
            .onChange(of: transcript) { _ in approved = false }
            .onChange(of: assignments) { _ in approved = false }
        }
    }
}

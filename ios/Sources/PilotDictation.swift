import SwiftUI
import Speech
import AVFoundation

// Local-only, explicitly started dictation for pilot reports.
final class PilotDictation: ObservableObject {
    @Published var transcript = ""
    @Published var status = ""
    @Published var recording = false
    @Published var requesting = false
    private let engine = AVAudioEngine()
    private var request: SFSpeechAudioBufferRecognitionRequest?
    private var task: SFSpeechRecognitionTask?
    private var tapInstalled = false
    private var sessionActive = false
    private var generation = UUID()

    func start(spanish: Bool) {
        guard !recording, !requesting else { return }
        stop()
        transcript = ""
        status = ""
        requesting = true
        let token = generation
        SFSpeechRecognizer.requestAuthorization { [weak self] permission in
            DispatchQueue.main.async {
                guard let self = self, self.generation == token else { return }
                guard permission == .authorized else {
                    self.requesting = false
                    self.status = spanish ? "Permita el reconocimiento de voz en Ajustes." : "Allow speech recognition in Settings."
                    return
                }
                AVAudioSession.sharedInstance().requestRecordPermission { [weak self] allowed in
                    DispatchQueue.main.async {
                        guard let self = self, self.generation == token else { return }
                        self.requesting = false
                        guard allowed else {
                            self.status = spanish ? "Permita el micrófono en Ajustes." : "Allow microphone access in Settings."
                            return
                        }
                        self.begin(spanish: spanish, token: token)
                    }
                }
            }
        }
    }

    private func begin(spanish: Bool, token: UUID) {
        guard let recognizer = SFSpeechRecognizer(locale: Locale(identifier: spanish ? "es-MX" : "en-US")),
              recognizer.isAvailable, recognizer.supportsOnDeviceRecognition else {
            status = spanish ? "Reconocimiento local no disponible. Escriba la nota." : "On-device recognition unavailable. Type the note instead."
            return
        }
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.record, mode: .measurement)
            try session.setActive(true)
            sessionActive = true
            let input = engine.inputNode
            let format = input.outputFormat(forBus: 0)
            guard format.sampleRate > 0, format.channelCount > 0 else { throw NSError(domain: "PilotDictation", code: 1) }
            let bufferRequest = SFSpeechAudioBufferRecognitionRequest()
            bufferRequest.requiresOnDeviceRecognition = true
            bufferRequest.shouldReportPartialResults = true
            request = bufferRequest
            input.installTap(onBus: 0, bufferSize: 1024, format: format) { buffer, _ in
                bufferRequest.append(buffer)
            }
            tapInstalled = true
            engine.prepare()
            try engine.start()
            recording = true
            task = recognizer.recognitionTask(with: bufferRequest) { [weak self] result, error in
                DispatchQueue.main.async {
                    guard let self = self, self.generation == token else { return }
                    if let result { self.transcript = result.bestTranscription.formattedString }
                    if error != nil || result?.isFinal == true {
                        if error != nil { self.status = spanish ? "La grabación terminó. Revise el texto." : "Recording ended. Review the text." }
                        self.stop()
                    }
                }
            }
        } catch {
            stop()
            status = spanish ? "No se pudo iniciar el micrófono." : "Could not start microphone."
        }
    }

    func stop() {
        generation = UUID()
        requesting = false
        if engine.isRunning { engine.stop() }
        if tapInstalled { engine.inputNode.removeTap(onBus: 0); tapInstalled = false }
        request?.endAudio()
        task?.cancel()
        task = nil
        request = nil
        recording = false
        if sessionActive {
            try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
            sessionActive = false
        }
    }
}

struct PilotDictationSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var scenePhase
    @StateObject private var dictation = PilotDictation()
    @State private var spanish = false
    let onSave: (String) -> Void
    var body: some View {
        NavigationStack {
            Form {
                Text("Speak one note at a time. Review the transcript before adding it. / Dicte una nota a la vez y revise el texto.")
                Picker("Spoken language / Idioma hablado", selection: $spanish) {
                    Text("English").tag(false)
                    Text("Español").tag(true)
                }.disabled(dictation.recording || dictation.requesting)
                if dictation.recording {
                    Button("Stop recording / Detener", role: .destructive) { dictation.stop() }
                } else {
                    Button("Start recording / Grabar") { dictation.start(spanish: spanish) }
                        .disabled(dictation.requesting)
                }
                if dictation.requesting { ProgressView() }
                if !dictation.status.isEmpty { Text(dictation.status) }
                TextEditor(text: $dictation.transcript).frame(minHeight: 120)
                    .disabled(dictation.recording || dictation.requesting)
                Button("Add reviewed note / Agregar nota") {
                    onSave(dictation.transcript.trimmingCharacters(in: .whitespacesAndNewlines))
                    dismiss()
                }.disabled(dictation.recording || dictation.requesting || dictation.transcript.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
            .navigationTitle("Voice note / Nota de voz")
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dictation.stop(); dismiss() } } }
            .onDisappear { dictation.stop() }
            .onChange(of: scenePhase) { phase in if phase != .active { dictation.stop() } }
        }
    }
}

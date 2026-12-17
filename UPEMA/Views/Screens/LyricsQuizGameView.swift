import SwiftUI

struct LyricsQuizGameView: View {
    @StateObject private var game = LyricsQuizGame()
    @FocusState private var answerIsFocused: Bool

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                scoreHeader

                if game.phase == .notStarted || game.phase == .gameOver {
                    startCard
                } else {
                    questionCard
                }
            }
            .padding()
        }
        .background(Color.black)
    }

    private var scoreHeader: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("Aciertos totales")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text("\(game.totalCorrect)")
                    .font(.title.bold())
                    .foregroundStyle(.orange)
            }
            Spacer()
            VStack(spacing: 4) {
                Text("Vidas")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                PenguinLifeMeter(halfLives: game.halfLives)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text("Racha")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text("\(game.streak)/4")
                    .font(.title.bold())
            }
        }
        .padding(14)
        .background(Color.white.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private var startCard: some View {
        VStack(spacing: 18) {
            Image(systemName: game.phase == .gameOver ? "arrow.counterclockwise.circle.fill" : "text.badge.checkmark")
                .font(.system(size: 56))
                .foregroundStyle(.orange)
            Text(game.phase == .gameOver ? "Fin de la partida" : "Trivial pingüino")
                .font(.largeTitle.bold())
                .multilineTextAlignment(.center)
            Text(game.phase == .gameOver
                 ? "Has completado correctamente \(game.totalCorrect) letras."
                 : "Completa la palabra que falta en cada letra de Un Pingüino en mi Ascensor.")
                .font(.title3)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            VStack(alignment: .leading, spacing: 9) {
                Label("Empiezas con 3 pingüinos de vida", systemImage: "heart.fill")
                Label("Cada fallo resta un pingüino", systemImage: "xmark.circle.fill")
                Label("Cada 4 aciertos seguidos recuperas un pingüino", systemImage: "flame.fill")
            }
            .font(.subheadline)
            .foregroundStyle(.secondary)

            if let error = game.loadError {
                Text(error)
                    .font(.footnote)
                    .foregroundStyle(.red)
                    .multilineTextAlignment(.center)
            }

            Button(game.phase == .gameOver ? "Jugar otra vez" : "Comenzar") {
                game.startGame()
                answerIsFocused = true
            }
            .buttonStyle(OrangeGameButtonStyle())
            .disabled(game.questions.isEmpty)
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .background(Color.white.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private var questionCard: some View {
        VStack(spacing: 18) {
            if let result = game.result {
                resultView(result)
            } else if let question = game.currentQuestion {
                VStack(spacing: 16) {
                    Text(question.cancion)
                        .font(.headline)
                        .foregroundStyle(.orange)
                        .multilineTextAlignment(.center)
                    Text(question.albumYearText)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)

                    Text(question.pregunta)
                        .font(.title2.bold())
                        .lineSpacing(6)
                        .multilineTextAlignment(.center)
                        .padding(.vertical, 16)
                        .frame(maxWidth: .infinity)
                        .background(Color.white.opacity(0.06))
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

                    TextField("Escribe la palabra que falta", text: $game.answerText)
                        .textInputAutocapitalization(.words)
                        .autocorrectionDisabled()
                        .submitLabel(.done)
                        .focused($answerIsFocused)
                        .onSubmit { submitAnswer() }
                        .padding(14)
                        .background(Color.white.opacity(0.1))
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                    Button("Comprobar respuesta") { submitAnswer() }
                        .buttonStyle(OrangeGameButtonStyle())
                        .disabled(game.answerText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity)
        .background(Color.white.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private func resultView(_ result: LyricsQuizGame.Result) -> some View {
        VStack(spacing: 14) {
            PenguinGameArtwork.image
                .resizable()
                .scaledToFit()
                .frame(maxHeight: 260)
                .background(Color.black)
                .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            Text(result.isCorrect ? "¡Correcto!" : "Respuesta incorrecta")
                .font(.largeTitle.bold())
                .foregroundStyle(result.isCorrect ? .green : .red)
            Text("La palabra era:")
                .foregroundStyle(.secondary)
            Text(result.question.respuesta)
                .font(.title.bold())
                .multilineTextAlignment(.center)
            Button(game.halfLives > 0 ? "Siguiente pregunta" : "Ver resultado") {
                game.nextAfterResult()
                answerIsFocused = game.phase == .playing
            }
            .buttonStyle(OrangeGameButtonStyle())
        }
    }

    private func submitAnswer() {
        answerIsFocused = false
        game.submitAnswer()
    }
}

@MainActor
final class LyricsQuizGame: ObservableObject {
    enum Phase { case notStarted, playing, gameOver }

    struct Result {
        let isCorrect: Bool
        let question: LyricsQuizQuestion
    }

    @Published var phase: Phase = .notStarted
    @Published var halfLives = 6
    @Published var totalCorrect = 0
    @Published var streak = 0
    @Published var answerText = ""
    @Published var currentQuestion: LyricsQuizQuestion?
    @Published var result: Result?
    @Published private(set) var questions: [LyricsQuizQuestion] = []
    @Published private(set) var loadError: String?

    private var deck: [LyricsQuizQuestion] = []

    init(bundle: Bundle = .main) {
        do {
            guard let url = bundle.url(forResource: "juego_completar_letras", withExtension: "json") else {
                throw LyricsQuizError.missingFile
            }
            let data = try Data(contentsOf: url)
            questions = try JSONDecoder().decode(LyricsQuizCatalog.self, from: data).preguntas
        } catch {
            loadError = "No se pudo cargar el trivial: \(error.localizedDescription)"
        }
    }

    func startGame() {
        halfLives = 6
        totalCorrect = 0
        streak = 0
        phase = .playing
        deck = questions.shuffled()
        prepareQuestion()
    }

    func submitAnswer() {
        guard let question = currentQuestion, result == nil else { return }
        let correct = Self.normalized(answerText) == Self.normalized(question.respuesta)

        if correct {
            totalCorrect += 1
            streak += 1
            if streak == 4 {
                halfLives += 2
                streak = 0
            }
        } else {
            halfLives = max(0, halfLives - 2)
            streak = 0
        }
        result = Result(isCorrect: correct, question: question)
    }

    func nextAfterResult() {
        guard halfLives > 0 else {
            phase = .gameOver
            currentQuestion = nil
            result = nil
            return
        }
        prepareQuestion()
    }

    private func prepareQuestion() {
        if deck.isEmpty { deck = questions.shuffled() }
        guard !deck.isEmpty else {
            phase = .gameOver
            return
        }
        currentQuestion = deck.removeLast()
        answerText = ""
        result = nil
    }

    private static func normalized(_ value: String) -> String {
        value.trimmingCharacters(in: .whitespacesAndNewlines)
            .folding(options: [.diacriticInsensitive, .caseInsensitive], locale: Locale(identifier: "es_ES"))
            .replacingOccurrences(of: "’", with: "'")
    }
}

private struct LyricsQuizCatalog: Decodable {
    let preguntas: [LyricsQuizQuestion]
}

struct LyricsQuizQuestion: Decodable, Identifiable {
    let id: String
    let cancion: String
    let album: String
    let anio: Int?
    let pregunta: String
    let respuesta: String

    var albumYearText: String {
        [album, anio.map(String.init)].compactMap { $0 }.joined(separator: " · ")
    }

    // El campo "categoria" existe en el JSON, pero se omite deliberadamente
    // del modelo y nunca se muestra en la interfaz del juego.
}

private enum LyricsQuizError: LocalizedError {
    case missingFile
    var errorDescription: String? { "No se encontró juego_completar_letras.json." }
}

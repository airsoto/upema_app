import AVFoundation
import SwiftUI
import UIKit

struct SongQuizGameView: View {
    @StateObject private var game: SongQuizGame

    init(songs: [Song]) {
        _game = StateObject(wrappedValue: SongQuizGame(songs: songs))
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                scoreHeader

                if game.phase == .notStarted || game.phase == .gameOver {
                    startCard
                } else {
                    gameCard
                }
            }
            .padding()
        }
        .background(Color.black)
        .onDisappear { game.stopAudio() }
    }

    private var scoreHeader: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Aciertos")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text("\(game.score)")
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
                Text("Récord")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text("\(game.highScore)")
                    .font(.title.bold())
            }
        }
        .padding(14)
        .background(Color.white.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private var startCard: some View {
        VStack(spacing: 18) {
            Image(systemName: game.phase == .gameOver ? "arrow.counterclockwise.circle.fill" : "music.note.list")
                .font(.system(size: 54))
                .foregroundStyle(.orange)
            Text(game.phase == .gameOver ? "Fin de la partida" : "Adivina la canción")
                .font(.largeTitle.bold())
                .multilineTextAlignment(.center)
            Text(game.phase == .gameOver
                 ? "Has acertado \(game.score) canciones."
                 : "Escucha un segundo elegido al azar y descubre qué canción es.")
                .font(.title3)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            VStack(alignment: .leading, spacing: 9) {
                Label("Empiezas con 3 pingüinos de vida", systemImage: "heart.fill")
                Label("Otra pista o tres opciones cuestan medio pingüino", systemImage: "lightbulb.fill")
                Label("Cada 3 aciertos seguidos recuperas un pingüino", systemImage: "flame.fill")
            }
            .font(.subheadline)
            .foregroundStyle(.secondary)
            Button(game.phase == .gameOver ? "Jugar otra vez" : "Comenzar") {
                game.startGame()
            }
            .buttonStyle(OrangeGameButtonStyle())
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .background(Color.white.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private var gameCard: some View {
        VStack(spacing: 18) {
            if let feedback = game.feedback {
                resultView(feedback)
            } else {
                guessingView
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity)
        .background(Color.white.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private var guessingView: some View {
        VStack(spacing: 16) {
            Text("¿Qué canción es?")
                .font(.title.bold())
            Text("Racha: \(game.streak)/3")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.orange)

            Button {
                game.replaySnippet()
            } label: {
                Label(game.isLoading ? "Preparando audio…" : "Escuchar fragmento", systemImage: game.isPlaying ? "waveform" : "play.fill")
            }
            .buttonStyle(OrangeGameButtonStyle())
            .disabled(game.isLoading)

            VStack(spacing: 8) {
                TextField("Escribe al menos 3 letras", text: $game.query)
                    .textInputAutocapitalization(.sentences)
                    .autocorrectionDisabled()
                    .padding(13)
                    .background(Color.white.opacity(0.1))
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                ForEach(game.suggestions.prefix(5), id: \.id) { song in
                    Button {
                        game.choose(song)
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(song.titulo).fontWeight(.semibold)
                                Text(song.albumTitle).font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Image(systemName: "checkmark.circle")
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 8)
                    .background(Color.white.opacity(0.06))
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
            }

            if game.multipleChoiceOptions.isEmpty {
                HStack(spacing: 10) {
                    Button("Otro segundo (½ vida)") { game.addSecond() }
                        .buttonStyle(SecondaryGameButtonStyle())
                    Button("3 opciones (½ vida)") { game.showMultipleChoice() }
                        .buttonStyle(SecondaryGameButtonStyle())
                }
            } else {
                VStack(spacing: 9) {
                    Text("Elige una respuesta")
                        .font(.headline)
                    ForEach(game.multipleChoiceOptions, id: \.id) { song in
                        Button(song.titulo) { game.choose(song) }
                            .buttonStyle(SecondaryGameButtonStyle())
                    }
                }
            }

            if let error = game.errorMessage {
                VStack(spacing: 10) {
                    Text(error)
                        .font(.footnote)
                        .foregroundStyle(.red)
                        .multilineTextAlignment(.center)
                    Button("Probar otra canción") { game.skipUnavailableSong() }
                        .buttonStyle(SecondaryGameButtonStyle())
                }
            }
        }
    }

    private func resultView(_ feedback: SongQuizGame.Feedback) -> some View {
        VStack(spacing: 14) {
            PenguinGameArtwork.image
                .resizable()
                .scaledToFit()
                .frame(maxHeight: 260)
                .background(Color.black)
                .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            Text(feedback.isCorrect ? "¡Correcto!" : "No era esa")
                .font(.largeTitle.bold())
                .foregroundStyle(feedback.isCorrect ? .green : .red)
            Text(feedback.song.titulo)
                .font(.title2.bold())
                .multilineTextAlignment(.center)
            Text(feedback.song.albumTitle)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            Button(game.halfLives > 0 ? "Siguiente canción" : "Ver resultado") {
                game.nextAfterFeedback()
            }
            .buttonStyle(OrangeGameButtonStyle())
        }
    }
}

struct PenguinLifeMeter: View {
    let halfLives: Int

    var body: some View {
        HStack(spacing: 4) {
            ForEach(0..<max(3, Int(ceil(Double(halfLives) / 2.0))), id: \.self) { index in
                let amount = min(max(halfLives - index * 2, 0), 2)
                ZStack(alignment: .leading) {
                    PenguinGameArtwork.image
                        .resizable()
                        .scaledToFit()
                        .opacity(0.2)
                    if amount > 0 {
                        PenguinGameArtwork.image
                            .resizable()
                            .scaledToFit()
                            .mask(alignment: .leading) {
                                Rectangle().frame(maxWidth: amount == 2 ? .infinity : 17)
                            }
                    }
                }
                .frame(width: 34, height: 34)
            }
        }
        .animation(.easeInOut, value: halfLives)
    }
}

struct OrangeGameButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(.black)
            .padding(.horizontal, 18)
            .padding(.vertical, 13)
            .frame(maxWidth: .infinity)
            .background(Color.orange.opacity(configuration.isPressed ? 0.7 : 1))
            .clipShape(Capsule())
    }
}

struct SecondaryGameButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(.orange)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 12)
            .padding(.vertical, 11)
            .frame(maxWidth: .infinity)
            .background(Color.orange.opacity(configuration.isPressed ? 0.24 : 0.12))
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}

@MainActor
final class SongQuizGame: ObservableObject {
    enum Phase { case notStarted, guessing, gameOver }
    struct Feedback {
        let isCorrect: Bool
        let song: Song
    }

    @Published var phase: Phase = .notStarted
    @Published var halfLives = 6
    @Published var score = 0
    @Published var streak = 0
    @Published var query = ""
    @Published var feedback: Feedback?
    @Published var multipleChoiceOptions: [Song] = []
    @Published var isLoading = false
    @Published var isPlaying = false
    @Published var errorMessage: String?
    @Published private(set) var highScore: Int

    private let songs: [Song]
    private var answer: Song?
    private var player: AVPlayer?
    private var snippetStart: Double = 15
    private var snippetLength: Double = 1
    private var playbackTask: Task<Void, Never>?
    private var preparationTask: Task<Void, Never>?
    private let highScoreKey = "songQuizHighScore"

    init(songs: [Song]) {
        var seen = Set<String>()
        self.songs = songs.filter { song in
            guard song.hasPlayableSource else { return false }
            let key = song.titulo.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: .current)
            return seen.insert(key).inserted
        }
        highScore = UserDefaults.standard.integer(forKey: highScoreKey)
    }

    var suggestions: [Song] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.count >= 3 else { return [] }
        return songs.filter { $0.titulo.localizedCaseInsensitiveContains(trimmed) }
            .sorted { $0.titulo.localizedCaseInsensitiveCompare($1.titulo) == .orderedAscending }
    }

    func startGame() {
        halfLives = 6
        score = 0
        streak = 0
        phase = .guessing
        prepareRound()
    }

    func replaySnippet() { playSnippet() }

    func addSecond() {
        guard feedback == nil, spendHalfLife() else { return }
        snippetLength += 1
        playSnippet()
    }

    func showMultipleChoice() {
        guard let answer, feedback == nil, spendHalfLife() else { return }
        let distractors = Array(songs.filter { $0 != answer }.shuffled().prefix(2))
        multipleChoiceOptions = ([answer] + distractors).shuffled()
    }

    func choose(_ song: Song) {
        guard let answer, feedback == nil else { return }
        stopAudio()
        let correct = song.id == answer.id
        if correct {
            score += 1
            streak += 1
            if streak == 3 {
                halfLives += 2
                streak = 0
            }
            if score > highScore {
                highScore = score
                UserDefaults.standard.set(score, forKey: highScoreKey)
            }
        } else {
            halfLives = max(0, halfLives - 2)
            streak = 0
        }
        feedback = Feedback(isCorrect: correct, song: answer)
    }

    func nextAfterFeedback() {
        if halfLives <= 0 {
            phase = .gameOver
            stopAudio()
        } else {
            prepareRound()
        }
    }

    func skipUnavailableSong() {
        guard phase == .guessing else { return }
        prepareRound()
    }

    func stopAudio() {
        playbackTask?.cancel()
        preparationTask?.cancel()
        player?.pause()
        isPlaying = false
    }

    private func spendHalfLife() -> Bool {
        guard halfLives > 0 else { return false }
        halfLives -= 1
        if halfLives == 0 {
            phase = .gameOver
            stopAudio()
            return false
        }
        return true
    }

    private func prepareRound() {
        stopAudio()
        guard let next = songs.randomElement() else {
            errorMessage = "No hay canciones reproducibles disponibles para el juego."
            phase = .gameOver
            return
        }
        answer = next
        feedback = nil
        query = ""
        multipleChoiceOptions = []
        snippetLength = 1
        errorMessage = nil
        isLoading = true

        preparationTask = Task { [weak self] in
            guard let self else { return }
            do {
                guard let url = try await Self.audioURL(for: next) else {
                    throw URLError(.badURL)
                }
                let asset = AVURLAsset(url: url)
                let loadedDuration = try await asset.load(.duration)
                let duration = loadedDuration.seconds
                guard !Task.isCancelled else { return }
                let maximum = max(15, duration - 25)
                self.snippetStart = maximum > 15 ? Double.random(in: 15...maximum) : 0
                self.player = AVPlayer(playerItem: AVPlayerItem(asset: asset))
                self.isLoading = false
                self.playSnippet()
            } catch is CancellationError {
                return
            } catch {
                guard !Task.isCancelled else { return }
                self.isLoading = false
                self.errorMessage = "No se pudo cargar este fragmento. Pulsa ‘Siguiente’ para probar otra canción."
            }
        }
    }

    private func playSnippet() {
        guard let player, !isLoading else { return }
        playbackTask?.cancel()
        player.pause()
        player.seek(to: CMTime(seconds: snippetStart, preferredTimescale: 600), toleranceBefore: .zero, toleranceAfter: .zero)
        player.play()
        isPlaying = true
        let nanoseconds = UInt64(max(0.1, snippetLength) * 1_000_000_000)
        playbackTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: nanoseconds)
            guard !Task.isCancelled, let self else { return }
            self.player?.pause()
            self.isPlaying = false
        }
    }

    private static func audioURL(for song: Song) async throws -> URL? {
        if let pageURL = song.bandcampPageURL {
            let (data, response) = try await URLSession.shared.data(from: pageURL)
            guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
                throw URLError(.badServerResponse)
            }
            if let stream = BandcampStreamResolver.streamURL(from: data) { return stream }
        }
        return song.directAudioURL
    }
}

enum PenguinGameArtwork {
    // The original elevator illustration is already bundled with the app.
    // Clip its exact full-body character; no external image or backdrop is used.
    static let cutout: UIImage? = {
        guard let url = Bundle.main.url(forResource: "ascensor_pinguino_animado", withExtension: "html"),
              let html = try? String(contentsOf: url, encoding: .utf8),
              let start = html.range(of: "data:image/webp;base64,"),
              let end = html[start.upperBound...].firstIndex(of: "'"),
              let bytes = Data(base64Encoded: String(html[start.upperBound..<end])),
              let source = UIImage(data: bytes) else { return nil }
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = false
        let crop = CGRect(x: 86, y: 645, width: 462, height: 821)
        return UIGraphicsImageRenderer(size: crop.size, format: format).image { renderer in
            let ctx = renderer.cgContext
            ctx.translateBy(x: -crop.minX, y: -crop.minY)
            let p = UIBezierPath()
            p.move(to: CGPoint(x: 350, y: 655))
            p.addCurve(to: CGPoint(x: 341, y: 681), controlPoint1: CGPoint(x: 373, y: 650), controlPoint2: CGPoint(x: 362, y: 666))
            p.addCurve(to: CGPoint(x: 371, y: 689), controlPoint1: CGPoint(x: 365, y: 677), controlPoint2: CGPoint(x: 383, y: 683))
            p.addLine(to: CGPoint(x: 352, y: 706))
            p.addQuadCurve(to: CGPoint(x: 413, y: 752), controlPoint: CGPoint(x: 399, y: 715))
            p.addQuadCurve(to: CGPoint(x: 433, y: 777), controlPoint: CGPoint(x: 433, y: 747))
            p.addLine(to: CGPoint(x: 432, y: 825))
            p.addCurve(to: CGPoint(x: 515, y: 904), controlPoint1: CGPoint(x: 475, y: 843), controlPoint2: CGPoint(x: 520, y: 877))
            p.addQuadCurve(to: CGPoint(x: 483, y: 927), controlPoint: CGPoint(x: 521, y: 927))
            p.addQuadCurve(to: CGPoint(x: 292, y: 904), controlPoint: CGPoint(x: 390, y: 930))
            p.addQuadCurve(to: CGPoint(x: 280, y: 963), controlPoint: CGPoint(x: 270, y: 921))
            p.addQuadCurve(to: CGPoint(x: 342, y: 988), controlPoint: CGPoint(x: 314, y: 968))
            p.addQuadCurve(to: CGPoint(x: 523, y: 934), controlPoint: CGPoint(x: 435, y: 953))
            p.addQuadCurve(to: CGPoint(x: 539, y: 948), controlPoint: CGPoint(x: 548, y: 928))
            p.addCurve(to: CGPoint(x: 416, y: 1121), controlPoint1: CGPoint(x: 510, y: 1025), controlPoint2: CGPoint(x: 458, y: 1090))
            p.addCurve(to: CGPoint(x: 394, y: 1334), controlPoint1: CGPoint(x: 448, y: 1190), controlPoint2: CGPoint(x: 429, y: 1283))
            p.addQuadCurve(to: CGPoint(x: 465, y: 1363), controlPoint: CGPoint(x: 443, y: 1338))
            p.addQuadCurve(to: CGPoint(x: 439, y: 1386), controlPoint: CGPoint(x: 481, y: 1377))
            p.addQuadCurve(to: CGPoint(x: 430, y: 1418), controlPoint: CGPoint(x: 457, y: 1420))
            p.addQuadCurve(to: CGPoint(x: 288, y: 1403), controlPoint: CGPoint(x: 332, y: 1430))
            p.addQuadCurve(to: CGPoint(x: 284, y: 1370), controlPoint: CGPoint(x: 278, y: 1393))
            p.addLine(to: CGPoint(x: 260, y: 1387))
            p.addQuadCurve(to: CGPoint(x: 281, y: 1425), controlPoint: CGPoint(x: 277, y: 1408))
            p.addQuadCurve(to: CGPoint(x: 257, y: 1442), controlPoint: CGPoint(x: 281, y: 1445))
            p.addQuadCurve(to: CGPoint(x: 166, y: 1458), controlPoint: CGPoint(x: 199, y: 1457))
            p.addQuadCurve(to: CGPoint(x: 154, y: 1435), controlPoint: CGPoint(x: 151, y: 1455))
            p.addQuadCurve(to: CGPoint(x: 121, y: 1424), controlPoint: CGPoint(x: 116, y: 1442))
            p.addQuadCurve(to: CGPoint(x: 177, y: 1387), controlPoint: CGPoint(x: 134, y: 1404))
            p.addCurve(to: CGPoint(x: 130, y: 1237), controlPoint1: CGPoint(x: 149, y: 1353), controlPoint2: CGPoint(x: 137, y: 1288))
            p.addCurve(to: CGPoint(x: 98, y: 1162), controlPoint1: CGPoint(x: 101, y: 1218), controlPoint2: CGPoint(x: 89, y: 1190))
            p.addCurve(to: CGPoint(x: 175, y: 987), controlPoint1: CGPoint(x: 100, y: 1091), controlPoint2: CGPoint(x: 144, y: 1031))
            p.addCurve(to: CGPoint(x: 185, y: 862), controlPoint1: CGPoint(x: 213, y: 934), controlPoint2: CGPoint(x: 186, y: 896))
            p.addCurve(to: CGPoint(x: 256, y: 722), controlPoint1: CGPoint(x: 151, y: 804), controlPoint2: CGPoint(x: 191, y: 749))
            p.addCurve(to: CGPoint(x: 350, y: 655), controlPoint1: CGPoint(x: 291, y: 701), controlPoint2: CGPoint(x: 306, y: 666))
            p.close()
            p.addClip()
            source.draw(in: CGRect(x: 0, y: 0, width: 1024, height: 1536))
        }
    }()
    static var image: Image {
        if let cutout { return Image(uiImage: cutout) }
        return Image("QuizLife")
    }
}

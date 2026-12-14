
import SwiftUI
import UIKit

struct ContentView: View {
    @State private var usedWords = [String]()
    @State private var rootWord = ""
    @State private var newWord = ""

    @State private var errorTitle = ""
    @State private var errorMessage = ""
    @State private var showingError = false

    // Calculate score based on total letters
    var score: Int {
        usedWords.reduce(0) { $0 + $1.count }
    }

    var body: some View {
        NavigationStack {
            List {
                // MARK: - Score Section

                Section {
                    HStack {
                        Label("Your Score", systemImage: "star.fill")
                            .font(.headline)

                        Spacer()

                        Text("\(score)")
                            .font(.title.bold())
                            .foregroundStyle(.blue)
                    }
                }

                // MARK: - Enter Word Section

                Section {
                    TextField("Enter your word", text: $newWord)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                }

                // MARK: - Used Words Section

                Section {
                    ForEach(usedWords, id: \.self) { word in
                        HStack {
                            Image(systemName: "\(word.count).circle")
                            Text(word)

                            Spacer()

                            Text("+\(word.count)")
                                .foregroundStyle(.green)
                                .font(.caption.bold())
                        }
                    }
                } header: {
                    Text("Used Words")
                }
            }
            .navigationTitle(rootWord)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: startGame) {
                        Label("New Game", systemImage: "arrow.clockwise")
                    }
                }
            }
            .onSubmit(addNewWord)
            .onAppear(perform: startGame)
            .alert(errorTitle, isPresented: $showingError) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(errorMessage)
            }
        }
    }

    // MARK: - Add New Word

    func addNewWord() {
        let answer = newWord.lowercased()
            .trimmingCharacters(in: .whitespacesAndNewlines)

        guard !answer.isEmpty else {
            return
        }

        // Check minimum word length
        guard answer.count >= 3 else {
            wordError(
                title: "Too short",
                message: "Words must be at least 3 letters long!"
            )
            return
        }

        // Prevent using the start word
        guard answer != rootWord.lowercased() else {
            wordError(
                title: "Start word not allowed",
                message: "You can't use the start word itself!"
            )
            return
        }

        // Check if word was already used
        guard isOriginal(word: answer) else {
            wordError(
                title: "Word used already",
                message: "Be more original!"
            )
            return
        }

        // Check if word can be made from root word
        guard isPossible(word: answer) else {
            wordError(
                title: "Word not possible",
                message: "You can't spell that word from '\(rootWord)'!"
            )
            return
        }

        // Check if word is real
        guard isReal(word: answer) else {
            wordError(
                title: "Word not recognized",
                message: "You can't just make them up, you know!"
            )
            return
        }

        // Add valid word
        withAnimation {
            usedWords.insert(answer, at: 0)
        }

        newWord = ""
    }

    // MARK: - Start Game

    func startGame() {
        guard let startWordsURL = Bundle.main.url(
            forResource: "start",
            withExtension: "txt"
        ) else {
            fatalError("Could not find start.txt in bundle.")
        }

        guard let startWords = try? String(
            contentsOf: startWordsURL,
            encoding: .utf8
        ) else {
            fatalError("Could not load start.txt.")
        }

        let allWords = startWords
            .components(separatedBy: .newlines)
            .map {
                $0.trimmingCharacters(in: .whitespacesAndNewlines)
            }
            .filter { !$0.isEmpty }

        guard !allWords.isEmpty else {
            fatalError("start.txt contains no words.")
        }

        // Choose a different starting word when possible
        let newWords = allWords.filter {
            $0.lowercased() != rootWord.lowercased()
        }

        rootWord = newWords.randomElement() ?? allWords.randomElement()!

        // Reset game
        usedWords.removeAll()
        newWord = ""
        showingError = false
    }

    // MARK: - Check Original Word

    func isOriginal(word: String) -> Bool {
        !usedWords.contains(word)
    }

    // MARK: - Check Possible Word

    func isPossible(word: String) -> Bool {
        var tempWord = rootWord.lowercased()

        for letter in word {
            if let position = tempWord.firstIndex(of: letter) {
                tempWord.remove(at: position)
            } else {
                return false
            }
        }

        return true
    }

    // MARK: - Check Real Word

    func isReal(word: String) -> Bool {
        let checker = UITextChecker()

        let range = NSRange(
            location: 0,
            length: word.utf16.count
        )

        let misspelledRange = checker.rangeOfMisspelledWord(
            in: word,
            range: range,
            startingAt: 0,
            wrap: false,
            language: "en"
        )

        return misspelledRange.location == NSNotFound
    }

    // MARK: - Show Error

    func wordError(title: String, message: String) {
        errorTitle = title
        errorMessage = message
        showingError = true
    }
}

#Preview {
    ContentView()
}

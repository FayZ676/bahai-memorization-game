import Foundation

struct ReleaseHighlight: Identifiable {
    let symbol: String
    let title: String
    let text: String

    var id: String { title }
}

struct ReleaseNote: Identifiable {
    let version: String
    let headline: String
    let highlights: [ReleaseHighlight]

    var id: String { version }
}

enum ReleaseNotes {
    static let all: [ReleaseNote] = [
        ReleaseNote(
            version: "2.4.1",
            headline: "Prayers are easier to read, and the whole prayer opens with a big first letter.",
            highlights: [
                ReleaseHighlight(
                    symbol: "text.alignleft",
                    title: "Easier to read",
                    text: "The words in a prayer now sit evenly apart. The lines no longer stretch to the edge."
                ),
                ReleaseHighlight(
                    symbol: "book",
                    title: "A big first letter",
                    text: "Tap the name of a prayer at the top. The whole prayer opens, with a large first letter. A small arrow by the name shows you can tap it."
                ),
                ReleaseHighlight(
                    symbol: "text.word.spacing",
                    title: "Memorize button",
                    text: "When you look at a prayer in the book, tap Memorize at the top to add it to your prayers."
                ),
                ReleaseHighlight(
                    symbol: "hand.tap",
                    title: "Hide many words",
                    text: "Press and hold a word. Then slide your finger over more words to hide them all."
                )
            ]
        ),
        ReleaseNote(
            version: "2.4",
            headline: "Choose how hidden words look, and see your place as you say a prayer.",
            highlights: [
                ReleaseHighlight(
                    symbol: "eye.slash",
                    title: "Lines or nothing",
                    text: "When you say a prayer out loud, a hidden word can show as a line, or as an empty space. Tap the three dots at the top of a prayer to choose."
                ),
                ReleaseHighlight(
                    symbol: "mic",
                    title: "See where you are",
                    text: "A soft green light sits where the next word goes, so you always know your place."
                ),
                ReleaseHighlight(
                    symbol: "eye",
                    title: "Words come back softly",
                    text: "Each word you say shows again slowly, from left to right."
                )
            ]
        ),
        ReleaseNote(
            version: "2.3.1",
            headline: "Verses now works on more iPhones.",
            highlights: [
                ReleaseHighlight(
                    symbol: "iphone",
                    title: "Share it with others",
                    text: "Friends and family whose iPhones do not have the newest update can now get Verses too."
                )
            ]
        ),
        ReleaseNote(
            version: "2.3",
            headline: "Put a prayer on your home screen, and see a star when you say a prayer from memory.",
            highlights: [
                ReleaseHighlight(
                    symbol: "square.grid.2x2",
                    title: "A prayer on your home screen",
                    text: "The Verses widget shows the prayer you have gone longest without practicing. Tap it to open that prayer."
                ),
                ReleaseHighlight(
                    symbol: "hand.tap",
                    title: "How to add it",
                    text: "Touch and hold an empty spot on your home screen. Tap Edit, then Add Widget, then find Verses."
                ),
                ReleaseHighlight(
                    symbol: "mic",
                    title: "Said from memory",
                    text: "Hide every word, then say the whole prayer from the start. When you finish, you see a star."
                )
            ]
        ),
        ReleaseNote(
            version: "2.2.1",
            headline: "A word you hide while you say the prayer now comes back when you say it.",
            highlights: [
                ReleaseHighlight(
                    symbol: "hand.tap",
                    title: "Hide it, then say it",
                    text: "Tap a word while you say the prayer to hide it. When you get to that word and say it, it shows again."
                ),
                ReleaseHighlight(
                    symbol: "questionmark",
                    title: "Help in the corner",
                    text: "In the welcome tour, the question mark button now sits in the bottom corner. When a prayer is open, it sits just above the buttons."
                )
            ]
        ),
        ReleaseNote(
            version: "2.2",
            headline: "You can now show or hide words while you say the prayer out loud.",
            highlights: [
                ReleaseHighlight(
                    symbol: "eye",
                    title: "See a word you forgot",
                    text: "Forgot a word while you say the prayer? Tap the empty space where it goes. The word shows, and you can keep going."
                ),
                ReleaseHighlight(
                    symbol: "hand.tap",
                    title: "Hide words as you go",
                    text: "Tap a word while you say the prayer to hide it. Tap away from the words when you want to stop."
                )
            ]
        ),
        ReleaseNote(
            version: "2.1",
            headline: "The words in the app now grow with the text size on your phone.",
            highlights: [
                ReleaseHighlight(
                    symbol: "textformat",
                    title: "Bigger words",
                    text: "If you make the words bigger on your phone, every part of this app gets bigger too. Nothing is left too small to read."
                ),
                ReleaseHighlight(
                    symbol: "leaf",
                    title: "No more trophies",
                    text: "The trophy at the top of your library is gone. Now it is just you and the prayer."
                ),
                ReleaseHighlight(
                    symbol: "waveform",
                    title: "Clearer when read aloud",
                    text: "If your phone reads the screen out loud, it now says the name of each button at the top."
                )
            ]
        ),
        ReleaseNote(
            version: "2.0.2",
            headline: "The last word you say now shows when you stop.",
            highlights: [
                ReleaseHighlight(
                    symbol: "mic",
                    title: "The last word shows",
                    text: "When you stop at the end of a paragraph, its last word now shows right away. You do not have to say the next line first."
                )
            ]
        ),
        ReleaseNote(
            version: "2.0.1",
            headline: "Saying a prayer out loud now keeps up with you.",
            highlights: [
                ReleaseHighlight(
                    symbol: "waveform",
                    title: "Keeps up with you",
                    text: "When you say a word, it now shows on the page much sooner."
                ),
                ReleaseHighlight(
                    symbol: "textformat",
                    title: "Names are heard",
                    text: "Names like \u{2018}Al\u{ED}, A\u{1E25}mad, and Bah\u{E1}\u{2019}u\u{2019}ll\u{E1}h now show when you say them."
                ),
                ReleaseHighlight(
                    symbol: "mic",
                    title: "Only what you say",
                    text: "A word no longer shows before you have said it. Each time you tap Recite, you start fresh."
                )
            ]
        ),
        ReleaseNote(
            version: "2.0",
            headline: "Verses has been rebuilt from the ground up, to be better in every way.",
            highlights: [
                ReleaseHighlight(
                    symbol: "arrow.counterclockwise",
                    title: "A fresh start",
                    text: "Rebuilding the app meant starting your library over. Your prayers and the words you had hidden could not come with us, and we are sorry. Add your prayers again with the book button, and they will be ready to memorize."
                ),
                ReleaseHighlight(
                    symbol: "waveform",
                    title: "It hears every word",
                    text: "Saying a prayer out loud now uses a new listener that runs entirely on your iPhone. It can tell Thy from my. If you miss a word twice, it shows you that word."
                ),
                ReleaseHighlight(
                    symbol: "mic",
                    title: "Just you and the prayer",
                    text: "Tap Recite and everything else fades away, so only the prayer is left. Tap the page when you want to stop."
                ),
                ReleaseHighlight(
                    symbol: "text.alignleft",
                    title: "The whole prayer on one page",
                    text: "A prayer is now one page you scroll through. Words you hide stay on the page, a little lighter, so you can always see what you have hidden. They go away only while you say the prayer out loud."
                ),
                ReleaseHighlight(
                    symbol: "leaf",
                    title: "Less to look at",
                    text: "The day streak, Speech History, the eye button, and the hand button are gone. The memorize button now puts a prayer straight into your library."
                )
            ]
        ),
        ReleaseNote(
            version: "1.10",
            headline: "Practice without speaking, and a few things feel more natural.",
            highlights: [
                ReleaseHighlight(
                    symbol: "hand.tap",
                    title: "Practice without speaking",
                    text: "Hold the microphone button, then choose the hand. Now each tap shows the next hidden word, so you can practice where you cannot speak out loud."
                ),
                ReleaseHighlight(
                    symbol: "chevron.left",
                    title: "Go back with a swipe",
                    text: "Put your finger on the left edge of the screen and slide it to the right to go back."
                ),
                ReleaseHighlight(
                    symbol: "textformat",
                    title: "Names look right",
                    text: "Letters with a dot under them, like the h in Aḥmad, now match the rest of the words."
                )
            ]
        ),
        ReleaseNote(
            version: "1.9",
            headline: "Reading aloud keeps up with you, and hidden words sit lighter on the page.",
            highlights: [
                ReleaseHighlight(
                    symbol: "mic",
                    title: "The page follows you",
                    text: "When you read a prayer out loud, the page moves on its own. The words you are saying stay in the middle of the screen, so you do not have to move the page yourself."
                ),
                ReleaseHighlight(
                    symbol: "waveform",
                    title: "Say it and see it",
                    text: "Say a hidden word out loud and the word comes back on the page, so you know you got it right."
                ),
                ReleaseHighlight(
                    symbol: "minus",
                    title: "A lighter line",
                    text: "The line that takes the place of a hidden word is thinner now, and it sits right under the word."
                ),
                ReleaseHighlight(
                    symbol: "book",
                    title: "A clearer walkthrough",
                    text: "The short tour of the app has arrows at the bottom. Tap them to go back to something you missed, or to move ahead."
                )
            ]
        ),
        ReleaseNote(
            version: "1.8",
            headline: "A new look, and a faster way to hide words.",
            highlights: [
                ReleaseHighlight(
                    symbol: "textformat",
                    title: "New text",
                    text: "Prayers use a new font, and the lines sit closer together. More of the prayer fits on the screen."
                ),
                ReleaseHighlight(
                    symbol: "minus",
                    title: "A line marks a hidden word",
                    text: "When you hide a word, a line takes its place. Tap any word to hide it. Tap the line to show the word again."
                ),
                ReleaseHighlight(
                    symbol: "eye",
                    title: "See every hidden word",
                    text: "Tap the eye next to the microphone to show all the hidden words. Tap it again to hide them."
                ),
                ReleaseHighlight(
                    symbol: "text.word.spacing",
                    title: "Hide a few words at once",
                    text: "Tap the new button next to the microphone to hide a few of the words on the screen at random. Hold the button to pick how many: 2, 4, 6, 8, or 10."
                ),
                ReleaseHighlight(
                    symbol: "sidebar.squares.leading",
                    title: "The side bar hides itself",
                    text: "The thin bar on the left of a prayer fades out while you read, and comes back when you scroll."
                ),
                ReleaseHighlight(
                    symbol: "book",
                    title: "A sorted library",
                    text: "The prayers you are memorizing sit at the top of the library. The ones you have archived are below them."
                )
            ]
        ),
        ReleaseNote(
            version: "1.7",
            headline: "Prayers are easier to read and move through.",
            highlights: [
                ReleaseHighlight(
                    symbol: "arrow.up.and.down",
                    title: "Moving through a prayer",
                    text: "Slide the page up to see the next part. Slide it down to go back. The bar on the left of the screen shows you how far along you are, and you can tap it to jump to any part."
                ),
                ReleaseHighlight(
                    symbol: "mic",
                    title: "More room to read",
                    text: "The round buttons now sit on top of the words instead of taking up space below them, so the prayer fills the whole screen."
                ),
                ReleaseHighlight(
                    symbol: "eye",
                    title: "A peek at hidden words",
                    text: "Tap the eye next to the microphone to bring your hidden words back for a moment, then let them go again."
                ),
                ReleaseHighlight(
                    symbol: "waveform",
                    title: "Say it out loud any time",
                    text: "You can read a prayer out loud and have the app listen, even when none of the words are hidden."
                ),
                ReleaseHighlight(
                    symbol: "text.quote",
                    title: "Your list of prayers",
                    text: "The top of your list now counts how many prayers you have memorized, next to the days you have kept going. Prayers are also named after their first few words, so they are easier to tell apart."
                )
            ]
        )
    ]

    static var latest: ReleaseNote? { all.first }

    static func note(for version: String) -> ReleaseNote? {
        all.first { $0.version == version }
    }

    static func unseen(version: String, settings: AppSettings) -> ReleaseNote? {
        guard settings.hasSeenWelcomeTour,
              settings.lastSeenReleaseNotesVersion != version else { return nil }
        return note(for: version)
    }
}

import SwiftUI

struct PassageTextView: View {
    @Environment(\.dismiss) private var dismiss
    let passage: Passage
    let store: AppStore

    private var fullText: String {
        (store.passage(withID: passage.id)?.text ?? passage.text).replacingOccurrences(of: "\n", with: "\n\n")
    }

    var body: some View {
        Screen {
            ScreenHeader(title: passage.title, onBack: { dismiss() })
        } content: {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    DropCapText(text: fullText)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    if let author = passage.author {
                        Colophon(author: author)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 16)
            }
            .fadeEdge(color: Theme.bg)
        }
    }
}

import SwiftUI
import UIKit

struct DropCapText: UIViewRepresentable {
    @Environment(\.fontScale) private var fontScale
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    let text: String
    var lineSpacing: CGFloat = 4
    var linesSpanned = 3

    func makeUIView(context: Context) -> DropCapTextView {
        DropCapTextView()
    }

    func updateUIView(_ view: DropCapTextView, context: Context) {
        let token = Typography.verse
        let size = token.scaledSize(scale: fontScale, dynamicType: dynamicTypeSize)
        let name = AppFont.serifName(for: token.weight, italic: token.isItalic)
        view.configure(
            text: text,
            font: UIFont(name: name, size: size) ?? .systemFont(ofSize: size),
            fontName: name,
            lineSpacing: lineSpacing,
            linesSpanned: linesSpanned,
            ink: UIColor(Theme.ink),
            capColor: UIColor(Theme.accent)
        )
    }

    func sizeThatFits(_ proposal: ProposedViewSize, uiView: DropCapTextView, context: Context) -> CGSize? {
        guard let width = proposal.width, width.isFinite else { return nil }
        return CGSize(width: width, height: uiView.height(for: width))
    }
}

final class DropCapTextView: UIView {
    private let textView = UITextView(usingTextLayoutManager: false)
    private let capLabel = UILabel()
    private static let initialSearchLimit = 3

    override init(frame: CGRect) {
        super.init(frame: frame)
        textView.isEditable = false
        textView.isSelectable = false
        textView.isScrollEnabled = false
        textView.isUserInteractionEnabled = false
        textView.backgroundColor = .clear
        textView.textContainerInset = .zero
        textView.textContainer.lineFragmentPadding = 0
        addSubview(textView)
        addSubview(capLabel)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func configure(
        text: String,
        font: UIFont,
        fontName: String,
        lineSpacing: CGFloat,
        linesSpanned: Int,
        ink: UIColor,
        capColor: UIColor
    ) {
        let paragraph = NSMutableParagraphStyle()
        paragraph.lineSpacing = lineSpacing
        let attributes: [NSAttributedString.Key: Any] = [.font: font, .foregroundColor: ink, .paragraphStyle: paragraph]

        guard let split = Self.split(text) else {
            capLabel.isHidden = true
            textView.textContainer.exclusionPaths = []
            textView.attributedText = NSAttributedString(string: text, attributes: attributes)
            return
        }

        let lineAdvance = font.lineHeight + lineSpacing
        let spanned = CGFloat(max(linesSpanned, 2) - 1)
        let capSize = font.pointSize * (spanned * lineAdvance + font.capHeight) / font.capHeight
        let capFont = UIFont(name: fontName, size: capSize) ?? .systemFont(ofSize: capSize)
        capLabel.isHidden = false
        capLabel.attributedText = NSAttributedString(string: split.initial, attributes: [.font: capFont, .foregroundColor: capColor])
        let capWidth = capLabel.intrinsicContentSize.width
        let baseline = spanned * lineAdvance + font.ascender
        capLabel.frame = CGRect(x: 0, y: baseline - capFont.ascender, width: capWidth, height: capFont.lineHeight)

        let gutter = font.pointSize * 0.3
        textView.textContainer.exclusionPaths = [
            UIBezierPath(rect: CGRect(x: 0, y: 0, width: capWidth + gutter, height: spanned * lineAdvance + font.lineHeight))
        ]
        textView.attributedText = NSAttributedString(string: split.rest, attributes: attributes)
        setNeedsLayout()
    }

    func height(for width: CGFloat) -> CGFloat {
        textView.frame.size.width = width
        textView.textContainer.size = CGSize(width: width, height: .greatestFiniteMagnitude)
        textView.layoutManager.ensureLayout(for: textView.textContainer)
        let textHeight = textView.layoutManager.usedRect(for: textView.textContainer).height
        let capBottom = capLabel.isHidden ? 0 : capLabel.frame.maxY
        return ceil(max(textHeight, capBottom))
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        textView.frame = bounds
    }

    private static func split(_ text: String) -> (initial: String, rest: String)? {
        guard let index = text.prefix(initialSearchLimit).firstIndex(where: \.isLetter) else { return nil }
        let end = text.index(after: index)
        let rest = text[end...].drop { $0 == " " }
        guard !rest.isEmpty else { return nil }
        return (String(text[..<end]), String(rest))
    }
}

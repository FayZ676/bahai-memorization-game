import SwiftUI

struct ScreenHeader: View {
    @Environment(\.fontScale) private var fontScale
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    let title: String
    let onTitleTap: (() -> Void)?
    let leading: AnyView
    let trailing: AnyView
    let slotWidth: CGFloat

    init(
        title: String,
        onTitleTap: (() -> Void)? = nil,
        slotWidth: CGFloat = 38,
        @ViewBuilder leading: () -> some View,
        @ViewBuilder trailing: () -> some View
    ) {
        self.title = title
        self.onTitleTap = onTitleTap
        self.slotWidth = slotWidth
        self.leading = AnyView(leading())
        self.trailing = AnyView(trailing())
    }

    init(title: String, onBack: @escaping () -> Void, onTitleTap: (() -> Void)? = nil, slotWidth: CGFloat = 38, @ViewBuilder trailing: () -> some View) {
        self.init(
            title: title,
            onTitleTap: onTitleTap,
            slotWidth: slotWidth,
            leading: { BackChevron(action: onBack) },
            trailing: trailing
        )
    }

    init(title: String, onBack: @escaping () -> Void, onTitleTap: (() -> Void)? = nil) {
        self.init(title: title, onBack: onBack, onTitleTap: onTitleTap) { Color.clear }
    }

    var body: some View {
        HStack(spacing: 12) {
            leading
                .frame(width: slotWidth, height: 38, alignment: .leading)

            Group {
                if let onTitleTap {
                    Button(action: onTitleTap) {
                        HStack(alignment: .firstTextBaseline, spacing: 6) {
                            titleText
                            Image(systemName: "chevron.right")
                                .appFont(Typography.caption.weight(.semibold))
                                .foregroundStyle(Theme.faint)
                                .alignmentGuide(.firstTextBaseline) { $0[VerticalAlignment.center] + titleCapHeight / 2 }
                        }
                        .frame(maxWidth: .infinity)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.haptic)
                } else {
                    titleText
                        .frame(maxWidth: .infinity)
                }
            }
            .frame(maxWidth: .infinity)

            trailing
                .frame(width: slotWidth, height: 38, alignment: .trailing)
        }
        .padding(.horizontal, 18)
        .padding(.top, 10)
        .padding(.bottom, 16)
        .dynamicTypeSize(...DynamicTypeScaling.toolbarLimit)
    }

    private var titleCapHeight: CGFloat {
        let token = Typography.passageTitle
        let size = token.scaledSize(scale: fontScale, dynamicType: min(dynamicTypeSize, DynamicTypeScaling.toolbarLimit))
        return UIFont(name: AppFont.serifName(for: token.weight, italic: token.isItalic), size: size)?.capHeight ?? size * 0.66
    }

    private var titleText: some View {
        Text(title)
            .appFont(Typography.passageTitle)
            .foregroundStyle(Theme.inkBright)
            .lineLimit(1)
    }
}

private struct BackChevron: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "chevron.left")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Theme.navIcon)
        }
        .buttonStyle(.icon)
    }
}

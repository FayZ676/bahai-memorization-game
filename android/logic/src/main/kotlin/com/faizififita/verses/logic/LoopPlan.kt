package com.faizififita.verses.logic

sealed interface LoopStage {
    data class Learn(val paragraph: Int) : LoopStage
    data class Join(val span: IntRange) : LoopStage
    data object Done : LoopStage

    val paragraphs: IntRange?
        get() = when (this) {
            is Learn -> paragraph..paragraph
            is Join -> span
            Done -> null
        }
}

data class LoopPlan(val anchor: Int, val paragraphCount: Int) {
    val opening: LoopStage get() = LoopStage.Learn(anchor)

    fun stage(after: LoopStage): LoopStage {
        val span = after.paragraphs ?: return LoopStage.Done
        val start = span.first - anchor
        val end = span.last - anchor
        val size = end - start + 1
        if (end == last) {
            return if (start == 0) LoopStage.Done else join(start - lowestBlock(start), end)
        }
        if ((start / size) % 2 == 1) {
            return join(start - size, end)
        }
        return LoopStage.Learn(anchor + end + 1)
    }

    private val last: Int get() = paragraphCount - 1 - anchor

    private fun join(start: Int, end: Int): LoopStage = LoopStage.Join((anchor + start)..(anchor + end))

    private fun lowestBlock(offset: Int): Int = offset and -offset
}

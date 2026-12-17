package com.faizififita.verses.feature.session

import android.content.Context
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.Job
import kotlinx.coroutines.MainScope
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext

class VoiceRecitationController(context: Context) {
    enum class State { Idle, PreparingModel, Listening, MicDenied, Failed }

    var state by mutableStateOf(State.Idle)
        private set
    var cursorIndex by mutableStateOf<Int?>(null)
        private set
    var onWordsMatched: (List<Int>) -> Unit = {}
    var onMiss: (Int) -> Unit = {}
    var onWordShown: (Int) -> Unit = {}
    var onCompleted: () -> Unit = {}

    private val capture = AudioCapture(context)
    private var listener: ConformerRecitation? = null
    private var owed = mutableSetOf<Int>()
    private var reached = 0
    private var endWord = 0
    private val misses = HashMap<Int, Int>()
    private val scope = MainScope()
    private var endGrace: Job? = null

    val isListening: Boolean get() = state == State.Listening

    fun prepare() {
        ConformerRecitation.preload()
    }

    fun denyMicrophone() {
        state = State.MicDenied
    }

    suspend fun start(words: List<String>, hiddenIndices: List<Int>, span: IntRange) {
        val from = span.first
        ConformerRecitation.trace("start words=${words.size} span=$span hidden=${hiddenIndices.size}")
        if (hiddenIndices.isEmpty()) return
        if (state != State.Idle && state != State.Failed && state != State.MicDenied) return
        state = State.PreparingModel
        try {
            val listener = ConformerRecitation.make(
                words, hiddenIndices, from,
                onCredits = { credit(it) },
                onFlash = { flash(it) },
            )
            if (state != State.PreparingModel) {
                listener.finish()
                return
            }
            this.listener = listener
            owed = hiddenIndices.toMutableSet()
            misses.clear()
            reached = from
            endWord = minOf(span.last + 1, words.size)
            cursorIndex = from
            withContext(Dispatchers.Default) { capture.start(listener) }
            if (state != State.PreparingModel) return
            state = State.Listening
        } catch (error: Throwable) {
            ConformerRecitation.trace("start FAILED $error")
            state = State.Failed
            teardown()
        }
    }

    fun updateHiddenIndices(hiddenIndices: List<Int>) {
        val listener = listener ?: return
        if (state != State.Listening) return
        listener.updateHidden(hiddenIndices)
        owed = hiddenIndices.toMutableSet()
        advance()
    }

    fun hasPassed(index: Int): Boolean = index < reached

    fun reveal(index: Int): Boolean {
        if (state != State.Listening || index !in owed) return false
        show(index)
        return true
    }

    fun stop() {
        if (state == State.Idle) return
        if (state != State.MicDenied) state = State.Idle
        teardown()
    }

    private fun credit(indices: List<Int>) {
        indices.maxOrNull()?.let { reached = maxOf(reached, it + 1) }
        val fresh = indices.filter { it in owed }
        if (fresh.isNotEmpty()) {
            owed.removeAll(fresh.toSet())
            onWordsMatched(fresh)
        }
        advance()
    }

    private fun advance() {
        if (state != State.Listening) return
        cursorIndex = minOf(reached, endWord - 1)
        val atEnd = reached >= endWord
        when {
            atEnd && owed.isEmpty() -> finish()
            atEnd -> finishAfter(PAUSE_AT_END)
            owed.isEmpty() -> finishAfter(QUIET_BEFORE_FINISHING)
            else -> endGrace?.cancel()
        }
    }

    private fun finishAfter(wait: Long) {
        endGrace?.cancel()
        endGrace = scope.launch {
            delay(wait)
            if (state == State.Listening) finish()
        }
    }

    private fun finish() {
        val skipped = owed.sorted()
        ConformerRecitation.trace("finished at $reached/$endWord, showing skipped $skipped")
        owed = mutableSetOf()
        skipped.forEach { onWordShown(it) }
        stop()
        onCompleted()
    }

    private fun flash(index: Int) {
        if (state != State.Listening || index !in owed) return
        onMiss(index)
        misses[index] = (misses[index] ?: 0) + 1
        if ((misses[index] ?: 0) < MISSES_BEFORE_SHOWING) return
        show(index)
    }

    private fun show(index: Int) {
        owed.remove(index)
        listener?.updateHidden(owed.toList())
        onWordShown(index)
        advance()
    }

    private fun teardown() {
        endGrace?.cancel()
        endGrace = null
        listener?.finish()
        listener = null
        capture.stop()
        cursorIndex = null
    }

    companion object {
        private const val MISSES_BEFORE_SHOWING = 2
        private const val PAUSE_AT_END = 1500L
        private const val QUIET_BEFORE_FINISHING = 5000L
    }
}

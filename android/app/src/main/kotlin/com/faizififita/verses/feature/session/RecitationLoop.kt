package com.faizififita.verses.feature.session

import androidx.compose.runtime.Stable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import com.faizififita.verses.logic.LoopPlan
import com.faizififita.verses.logic.LoopStage
import com.faizififita.verses.theme.Motion
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Job
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch

@Stable
class RecitationLoop(private val scope: CoroutineScope) {
    var isBetweenRounds by mutableStateOf(false)
        private set
    var fresh by mutableStateOf(emptySet<Int>())
        private set
    var plan: LoopPlan? = null
        private set
    var stage: LoopStage = LoopStage.Done
        private set
    var roundWasHidden = false
    private val steps = mutableListOf<Job>()

    fun beginBetweenRounds() {
        cancelSteps()
        isBetweenRounds = true
    }

    fun begin(plan: LoopPlan) {
        this.plan = plan
        stage = plan.opening
    }

    fun advanceStage() {
        val plan = plan ?: return
        stage = plan.stage(stage)
    }

    fun markFresh(index: Int) {
        fresh = fresh + index
    }

    fun settleFresh() {
        fresh = emptySet()
    }

    fun endBetweenRounds() {
        isBetweenRounds = false
    }

    fun after(millis: Int, action: () -> Unit) {
        steps += scope.launch {
            delay(millis.toLong())
            action()
        }
    }

    fun stop() {
        cancelSteps()
        isBetweenRounds = false
        fresh = emptySet()
    }

    private fun cancelSteps() {
        steps.forEach { it.cancel() }
        steps.clear()
    }

    companion object {
        fun stops(words: List<Int>, layout: PageLayout, viewportHeight: Float): List<List<Int>> {
            val reach = viewportHeight * Motion.LOOP_STOP_REACH
            val stops = mutableListOf<MutableList<Int>>()
            for (word in words.sorted()) {
                if (word !in layout.wordFrames.indices) continue
                val first = stops.lastOrNull()?.first()
                if (first != null && layout.wordFrames[word].rect.bottom - layout.wordFrames[first].rect.top <= reach) {
                    stops.last() += word
                } else {
                    stops += mutableListOf(word)
                }
            }
            return stops
        }
    }
}

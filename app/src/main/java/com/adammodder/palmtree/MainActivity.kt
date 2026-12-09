package com.adammodder.palmtree

import android.app.Activity
import android.graphics.Color
import android.os.Bundle
import android.view.Gravity
import android.widget.TextView

// Placeholder screen. Replace with the real game.
class MainActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val label = TextView(this).apply {
            text = "Super Palm Tree\narmeabi-v7a"
            textSize = 24f
            gravity = Gravity.CENTER
            setTextColor(Color.parseColor("#1B5E20"))
            setBackgroundColor(Color.parseColor("#E8F5E9"))
        }
        setContentView(label)
    }
}

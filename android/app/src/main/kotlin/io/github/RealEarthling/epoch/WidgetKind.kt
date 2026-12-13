@file:Suppress("PackageName")
package io.github.RealEarthling.epoch

/** The kinds of widgets; each has its own provider class and layout. */
enum class WidgetKind(
    val providerClass: Class<out EpochWidgetProvider>,
    val layoutId: Int,
    /** Used until the user has configured a widget. */
    val defaultValue: String,
) {
    TEXT(TextWidgetProvider::class.java, R.layout.widget_text, "date/local"),
    GRAPHIC(
        GraphicWidgetProvider::class.java,
        R.layout.widget_graphic,
        "analogClock24h/local",
    ),
}

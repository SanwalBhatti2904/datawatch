package dev.datawatch.widgets

import dev.datawatch.datawatch.R

/** Large 4x2 widget: download/upload plus usage summary row. */
class DataWatchWidgetProviderLarge : DataWatchWidgetProvider() {
    override val layoutRes: Int = R.layout.widget_large
}

package dev.datawatch.widgets

import dev.datawatch.datawatch.R

/** Medium 2x1 widget: download, upload, connection, last update. */
class DataWatchWidgetProviderMedium : DataWatchWidgetProvider() {
    override val layoutRes: Int = R.layout.widget_medium
}

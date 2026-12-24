pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import qs.Common

Singleton {
    readonly property real sidebarWidth: Theme.tahoeActive ? 236 : 320
    readonly property real compactBreakpoint: 700
    readonly property real contentMaxWidth: 920
    readonly property real windowWidth: 1100
    readonly property real windowHeight: 940
    readonly property real windowMinWidth: 500
    readonly property real windowMinHeight: 400
    readonly property real pagePaddingV: Theme.tahoeActive ? 12 : (Theme.spacingXL + Theme.densityStepM)
    readonly property real pageHeaderHeight: Theme.tahoeActive ? 52 : (Theme.fontSizeXXLarge + Theme.spacingXL + Theme.spacingM)
    readonly property real paneMargin: Theme.adwaitaActive || Theme.paperActive ? Theme.spacingL : Theme.windowInset
    readonly property real panePadding: Theme.tahoeActive ? 20 : Theme.spacingXL
    readonly property real paneRadius: Theme.stylePaneRadius
    readonly property real rowPaddingH: Theme.tahoeActive ? 14 : (Theme.spacingL + Theme.spacingXS + Theme.densityStepS)
    readonly property real rowPaddingV: Theme.tahoeActive ? 8 : (Theme.spacingL + Theme.densityStepS)
    readonly property real rowMinHeight: Theme.tahoeActive ? 38 : Math.max(Theme.listItemHeight + Theme.densityStepM, Theme.buttonHeightS + Theme.spacingXS)
    readonly property real rowMinHeightTwoLine: Theme.tahoeActive ? 50 : (Theme.listItemTwoLineHeight + Theme.densityStepM)
    readonly property real cardGap: Theme.tahoeActive ? 14 : (Theme.spacingL + Theme.densityStepS)
    readonly property real rowContentSpacing: Theme.tahoeActive ? 12 : Theme.spacingL
    readonly property real sectionLabelTopGap: Theme.tahoeActive ? 10 : Math.max(Theme.spacingXS, Theme.spacingS + Theme.densityStepS)
    readonly property real sectionLabelBottomGap: Theme.tahoeActive ? 6 : Theme.spacingM
    readonly property real navIconSize: Theme.avatarSize
    readonly property real navItemMinHeight: rowMinHeight
    readonly property real sidebarGroupGap: Theme.tahoeActive ? 14 : Theme.spacingS
    readonly property real buttonGroupCompactThreshold: Theme.spacingXL * 8
    readonly property real dropdownWidth: 220
    readonly property real dropdownChrome: Theme.spacingS * 2 + Theme.spacingXS + Theme.iconSize + Theme.spacingM
    readonly property real disabledOpacity: 0.38
    readonly property real highlightBlend: 0.2
    readonly property color paneColor: Theme.stylePaneColor
    readonly property color sidebarRowColor: Theme.adwaitaActive ? "transparent" : (Theme.tahoeActive ? "transparent" : (Theme.paperActive ? "transparent" : Theme.floatingWindowPaneSurface))
    readonly property color rowColor: Theme.styleCardColor
    readonly property color controlSurface: Theme.chipSurfaceNested
    readonly property color selectedRowColor: Theme.materialActive ? Theme.blend(rowColor, Theme.onSurface, Theme.stateLayerDrag) : Theme.styleSelectionColor
    readonly property int transitionDuration: Theme.expressiveDurations.expressiveFastSpatial
    readonly property int fadeDuration: Theme.expressiveDurations.expressiveEffects
    readonly property int flashHold: 1200
}

import QtQuick
import qs.Common
import qs.DCommon.Widgets

Rectangle {
    id: root

    property string iconName: ""
    property string title: ""
    property string hint: ""
    property string accent: ""
    property color tahoeTileColor: "#3b82f6"
    property bool active: false
    property bool highlighted: false
    property bool isFirstInGroup: true
    property bool isLastInGroup: true
    property int matchCount: -1

    signal clicked

    activeFocusOnTab: enabled
    Accessible.role: Accessible.Button
    Accessible.name: title
    Accessible.description: matchCount > 0 ? I18n.tr("%1, %2 matches", "accessible description of a settings page while searching, name then count").arg(hint).arg(matchCount) : hint
    Accessible.onPressAction: clicked()

    Keys.onPressed: event => {
        switch (event.key) {
        case Qt.Key_Space:
        case Qt.Key_Return:
        case Qt.Key_Enter:
            root.clicked();
            event.accepted = true;
            break;
        }
    }

    readonly property var accentPair: Theme.accent(accent)
    readonly property color badgeColor: Theme.tahoeActive ? tahoeTileColor : (Theme.materialActive ? (accentPair?.container ?? Theme.withAlpha(Theme.primary, Theme.tonalTintAlpha)) : "transparent")
    readonly property color glyphColor: Theme.tahoeActive ? "#ffffff" : (Theme.adwaitaActive || Theme.paperActive ? (active ? Theme.primary : Theme.surfaceText) : (accentPair?.onContainer ?? Theme.primary))
    readonly property real topRadius: Theme.materialActive ? (isFirstInGroup ? Theme.groupedListOuterRadius : Theme.groupedListInnerRadius) : (Theme.tahoeActive ? 9 : (Theme.adwaitaActive ? Theme.styleControlRadius : Theme.styleCardRadius))
    readonly property real bottomRadius: Theme.materialActive ? (isLastInGroup ? Theme.groupedListOuterRadius : Theme.groupedListInnerRadius) : topRadius

    width: parent?.width ?? 0
    height: Theme.tahoeActive ? 34 : Math.max(Theme.materialActive ? SettingsMetrics.navItemMinHeight : 44, textColumn.implicitHeight + Theme.spacingS * 2)
    topLeftRadius: topRadius
    topRightRadius: topRadius
    bottomLeftRadius: bottomRadius
    bottomRightRadius: bottomRadius
    border.width: Theme.materialActive ? Theme.layerOutlineWidth : (Theme.paperActive && active ? Theme.outlineWidth : 0)
    border.color: Theme.materialActive ? Theme.outlineMedium : Theme.styleBorderColor
    color: {
        if (active)
            return Theme.tahoeActive ? Theme.primary : SettingsMetrics.selectedRowColor;
        if (highlighted)
            return Theme.blend(SettingsMetrics.sidebarRowColor, Theme.primary, SettingsMetrics.highlightBlend);
        return SettingsMetrics.sidebarRowColor;
    }

    Rectangle {
        visible: Theme.paperActive && root.active
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.topMargin: Theme.spacingXS
        anchors.bottomMargin: Theme.spacingXS
        width: 3
        color: Theme.primary
    }

    Behavior on color {
        enabled: Theme.animationsEnabled
        ColorAnimation {
            duration: SettingsMetrics.fadeDuration
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.expressiveCurves.expressiveEffects
        }
    }

    Rectangle {
        anchors.fill: parent
        topLeftRadius: root.topRadius
        topRightRadius: root.topRadius
        bottomLeftRadius: root.bottomRadius
        bottomRightRadius: root.bottomRadius
        color: Theme.surfaceText
        opacity: mouseArea.pressed ? Theme.stateLayerPressed : (mouseArea.containsMouse ? Theme.stateLayerHover : 0)

        Behavior on opacity {
            enabled: Theme.animationsEnabled
            NumberAnimation {
                duration: SettingsMetrics.fadeDuration
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Theme.expressiveCurves.expressiveEffects
            }
        }
    }

    DRipple {
        id: ripple
        visible: !Theme.tahoeActive
        rippleColor: Theme.surfaceText
        topLeftRadius: root.topRadius
        topRightRadius: root.topRadius
        bottomLeftRadius: root.bottomRadius
        bottomRightRadius: root.bottomRadius
    }

    Rectangle {
        anchors.fill: parent
        anchors.margins: Theme.focusRingWidth / 2
        topLeftRadius: Math.max(0, root.topRadius - Theme.focusRingWidth / 2)
        topRightRadius: topLeftRadius
        bottomLeftRadius: Math.max(0, root.bottomRadius - Theme.focusRingWidth / 2)
        bottomRightRadius: bottomLeftRadius
        color: "transparent"
        border.width: Theme.focusRingWidth
        border.color: Theme.focusRingColor
        visible: root.activeFocus
    }

    Rectangle {
        id: iconCircle
        width: Theme.tahoeActive ? 22 : SettingsMetrics.navIconSize
        height: Theme.tahoeActive ? 22 : SettingsMetrics.navIconSize
        radius: Theme.tahoeActive ? 6 : Theme.fullRadius(width, height)
        anchors.left: parent.left
        anchors.leftMargin: Theme.tahoeActive ? 8 : Theme.spacingL
        anchors.verticalCenter: parent.verticalCenter
        color: root.badgeColor

        Behavior on color {
            enabled: Theme.animationsEnabled
            ColorAnimation {
                duration: SettingsMetrics.fadeDuration
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Theme.expressiveCurves.expressiveEffects
            }
        }

        DIcon {
            anchors.centerIn: parent
            name: root.iconName
            size: Theme.tahoeActive ? 14 : Theme.iconSizeMedium
            color: root.glyphColor
        }
    }

    StyledText {
        id: countBadge
        anchors.right: parent.right
        anchors.rightMargin: Theme.spacingL
        anchors.verticalCenter: parent.verticalCenter
        visible: root.matchCount > 0
        text: root.matchCount
        font.pixelSize: Theme.fontSizeSmall
        font.weight: Theme.fontWeightMedium
        color: Theme.tahoeActive && root.active ? Theme.onPrimary : Theme.primary
    }

    Column {
        id: textColumn
        anchors.left: iconCircle.right
        anchors.leftMargin: Theme.tahoeActive ? 10 : Theme.spacingM
        anchors.right: countBadge.visible ? countBadge.left : parent.right
        anchors.rightMargin: countBadge.visible ? Theme.spacingM : (Theme.tahoeActive ? 10 : Theme.spacingL)
        anchors.verticalCenter: parent.verticalCenter
        spacing: Theme.spacingXXS

        StyledText {
            width: parent.width
            text: root.title
            font.pixelSize: Theme.tahoeActive ? 13 : Theme.fontSizeMedium
            font.weight: Theme.tahoeActive ? (root.active ? Font.DemiBold : Font.Medium) : Theme.fontWeightMedium
            color: Theme.tahoeActive && root.active ? Theme.onPrimary : Theme.surfaceText
            elide: Text.ElideRight
            horizontalAlignment: Text.AlignLeft
        }

        StyledText {
            width: parent.width
            text: root.hint
            font.pixelSize: Theme.fontSizeSmall
            color: Theme.surfaceVariantText
            wrapMode: Text.WordWrap
            maximumLineCount: 2
            elide: Text.ElideRight
            visible: !Theme.tahoeActive && root.hint !== ""
            horizontalAlignment: Text.AlignLeft
        }
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onPressed: mouse => ripple.trigger(mouse.x, mouse.y)
        onClicked: root.clicked()
    }
}

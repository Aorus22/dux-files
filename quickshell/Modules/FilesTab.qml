pragma ComponentBehavior: Bound

import QtQuick
import qs.Common
import qs.DCommon.Widgets

StyledButton {
    id: tab

    focusPolicy: Qt.TabFocus

    property string label: ""
    property bool current: false
    property bool closable: true
    property bool dragging: false

    signal closeRequested
    signal dropHovered
    signal dropped(var drop)
    signal menuRequested(real pointX, real pointY)

    readonly property color contentColor: {
        if (Theme.materialActive)
            return current ? Theme.primary : Theme.onSurfaceVariant;
        return current ? Theme.surfaceText : Theme.surfaceVariantText;
    }

    implicitWidth: Math.max(FilesMetrics.tabMinWidth, Math.min(FilesMetrics.tabMaxWidth, title.implicitWidth + closeButton.width + Theme.spacingL))
    implicitHeight: Theme.paperActive ? FilesMetrics.tabHeight + 2 : FilesMetrics.tabHeight
    radius: Theme.paperActive ? 0 : (Theme.tahoeActive ? height / 2 : Theme.styleTabRadius)
    topLeftRadius: Theme.paperActive ? Theme.styleTabRadius : radius
    topRightRadius: Theme.paperActive ? Theme.styleTabRadius : radius
    bottomLeftRadius: Theme.paperActive ? 0 : radius
    bottomRightRadius: Theme.paperActive ? 0 : radius
    z: dragging ? 2 : (Theme.paperActive && current ? 1 : 0)
    color: {
        if (dragging)
            return Theme.surfaceContainerHigh;
        if (dropZone.containsDrag)
            return Theme.primaryContainer;
        if (Theme.paperActive)
            return current ? Theme.stylePaneColor : Theme.withAlpha(Theme.surfaceText, Theme.isLightMode ? 0.04 : 0.06);
        if (Theme.tahoeActive)
            return current ? (Theme.isLightMode ? Theme.surfaceContainerLowest : Theme.surfaceContainerHigh) : "transparent";
        if (Theme.adwaitaActive)
            return current ? Theme.styleSelectionColor : "transparent";
        return "transparent";
    }
    border.width: {
        if (Theme.tahoeActive && current)
            return Theme.outlineWidth;
        if (Theme.paperActive)
            return Theme.outlineWidth;
        return 0;
    }
    border.color: Theme.paperActive ? (current ? Theme.styleBorderColor : Theme.styleDividerColor) : Theme.styleBorderColor
    Accessible.role: Accessible.PageTab
    Accessible.name: label
    Accessible.selected: current

    // In Paper mode, erase the bottom border on the active tab so it merges into the sheet below.
    Rectangle {
        visible: Theme.paperActive && tab.current
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.leftMargin: Theme.outlineWidth
        anchors.rightMargin: Theme.outlineWidth
        height: Theme.outlineWidth + 1
        color: Theme.stylePaneColor
    }

    // Subtle top ink accent on active Paper notebook tab
    Rectangle {
        visible: Theme.paperActive && tab.current
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: Theme.spacingXS
        anchors.rightMargin: Theme.spacingXS
        height: 2
        color: Theme.primary
    }

    StateLayer {
        control: tab
        stateColor: tab.contentColor
    }

    DropArea {
        id: dropZone

        anchors.fill: parent
        onEntered: hoverSwitch.restart()
        onExited: hoverSwitch.stop()
        onDropped: drop => {
            hoverSwitch.stop();
            tab.dropped(drop);
        }
    }

    Timer {
        id: hoverSwitch

        interval: FilesMetrics.tabHoverDelay
        onTriggered: tab.dropHovered()
    }

    TapHandler {
        acceptedButtons: Qt.MiddleButton
        onTapped: {
            if (tab.closable)
                tab.closeRequested();
        }
    }

    TapHandler {
        acceptedButtons: Qt.RightButton
        onTapped: point => tab.menuRequested(point.position.x, point.position.y)
    }

    Keys.onPressed: event => {
        const shifted = (event.modifiers & Qt.ShiftModifier) !== 0;
        if (event.key !== Qt.Key_Menu && !(event.key === Qt.Key_F10 && shifted))
            return;
        event.accepted = true;
        tab.menuRequested(tab.width / 2, tab.height / 2);
    }

    FocusRing {
        visible: tab.visualFocus
    }

    StyledText {
        id: title

        anchors.left: parent.left
        anchors.leftMargin: Theme.spacingM
        anchors.right: closeButton.left
        anchors.rightMargin: Theme.spacingXXS
        anchors.verticalCenter: parent.verticalCenter
        text: tab.label
        color: tab.contentColor
        font.pixelSize: Theme.fontSizeSmall
        font.weight: tab.current ? Theme.fontWeightMedium : Theme.fontWeight
        elide: Text.ElideMiddle
    }

    DActionButton {
        id: closeButton

        anchors.right: parent.right
        anchors.rightMargin: Theme.spacingXXS
        anchors.verticalCenter: parent.verticalCenter
        visible: tab.closable
        width: visible ? Theme.buttonHeightXXS : 0
        buttonSize: Theme.buttonHeightXXS
        iconName: "close"
        iconSize: Theme.iconSizeSmall
        iconColor: tab.contentColor
        tooltipText: I18n.tr("Close tab", "tooltip on the button closing a tab")
        onClicked: tab.closeRequested()
    }

    Rectangle {
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        visible: Theme.materialActive
        width: tab.current ? Math.max(Theme.tabIndicatorMinWidth, tab.width - Theme.spacingL) : 0
        height: Theme.tabIndicatorHeight
        radius: Theme.cornerRadiusFull
        color: Theme.primary

        Behavior on width {
            enabled: Theme.animationsEnabled
            NumberAnimation {
                duration: Theme.expressiveDurations.expressiveFastSpatial
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Theme.expressiveCurves.expressiveFastSpatial
            }
        }
    }
}

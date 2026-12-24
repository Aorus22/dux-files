pragma ComponentBehavior: Bound

import QtQuick
import qs.Common
import qs.DCommon.Common as DC
import qs.DCommon.Widgets

Item {
    id: root

    required property var controls
    property bool customHeader: false
    property string title: ""
    property string subtitle: ""
    property bool closeEnabled: true
    property bool showBottomDivider: true
    default property alias actions: extraActionsHost.data

    readonly property bool compositorDecorated: controls !== null && !customHeader && !DC.Host.ownWindowDecorations
    readonly property bool hasActions: extraActionsHost.implicitWidth > 0
    readonly property bool collapsed: compositorDecorated && !hasActions
    readonly property bool materialHeader: Theme.materialActive
    readonly property bool tahoeHeader: Theme.tahoeActive
    readonly property bool adwaitaHeader: Theme.adwaitaActive
    readonly property bool paperHeader: Theme.paperActive
    readonly property bool winActive: root.Window.active
    readonly property bool canMin: controls?.canMinimize ?? false
    readonly property bool canMax: controls?.canMaximize ?? false
    readonly property bool isMax: controls?.targetWindow?.maximized ?? false
    readonly property real edgeInset: materialHeader ? Theme.windowInset : Theme.spacingM

    signal closeRequested

    implicitHeight: {
        if (collapsed)
            return materialHeader ? Theme.windowInset : 0;
        if (materialHeader)
            return Math.max(rightStrip.implicitHeight, titleBlock.implicitHeight) + Theme.windowInset * 2;
        return tahoeHeader ? 44 : 46;
    }
    height: implicitHeight
    visible: implicitHeight > 0
    LayoutMirroring.enabled: I18n.isRtl
    LayoutMirroring.childrenInherit: true

    component TrafficDot: MouseArea {
        id: dot

        property color activeColor: "#ff5f57"
        property string glyph: "close"
        property string accessibleLabel: ""
        property bool revealed: false
        signal triggered

        width: 26
        height: 32
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: triggered()
        Accessible.role: Accessible.Button
        Accessible.name: accessibleLabel
        Accessible.onPressAction: triggered()

        Rectangle {
            anchors.centerIn: parent
            width: 16
            height: width
            radius: width / 2
            color: root.winActive || dot.revealed ? dot.activeColor : Theme.withAlpha(Theme.surfaceText, 0.24)
            opacity: dot.pressed ? 0.65 : 1
            border.width: Theme.outlineWidth
            border.color: Theme.withAlpha(Theme.contrastDark, 0.14)

            DIcon {
                anchors.centerIn: parent
                visible: dot.revealed
                name: dot.glyph
                size: Math.round(parent.width * 0.7)
                color: Qt.rgba(0, 0, 0, 0.68)
            }
        }
    }

    component HeaderWinButton: DActionButton {
        property bool isClose: false

        buttonSize: root.materialHeader ? Theme.buttonHeightXS : 26
        iconSize: root.paperHeader ? 15 : Theme.iconSizeSmall
        circular: !root.paperHeader
        radius: root.paperHeader ? Theme.styleControlRadius : buttonSize / 2
        iconColor: root.materialHeader && isClose ? Theme.onSecondaryContainer : (root.materialHeader ? Theme.onSurfaceVariant : Theme.surfaceText)
        backgroundColor: {
            if (root.materialHeader)
                return isClose ? Theme.secondaryContainer : "transparent";
            if (root.paperHeader)
                return Theme.styleControlColor;
            return Theme.withAlpha(Theme.surfaceText, Theme.isLightMode ? 0.08 : 0.11);
        }
        border.width: root.paperHeader ? Theme.outlineWidth : 0
        border.color: root.paperHeader ? Theme.styleBorderColor : "transparent"
    }

    Rectangle {
        anchors.fill: parent
        visible: !root.collapsed && (root.adwaitaHeader || root.paperHeader)
        color: Theme.styleToolbarColor
    }

    MouseArea {
        anchors.fill: parent
        enabled: root.controls !== null && !root.compositorDecorated
        onPressed: root.controls.tryStartMove()
        onDoubleClicked: root.controls.tryToggleMaximize()
    }

    readonly property real controlsWidth: rightStrip.implicitWidth + edgeInset * 2
    readonly property real controlsEnd: controlsWidth

    Column {
        id: titleBlock

        visible: !root.compositorDecorated && !root.tahoeHeader
        readonly property real leftBound: root.edgeInset
        readonly property real rightBound: rightStrip.x - Theme.spacingM
        readonly property real symmetricReserve: Math.max(leftBound, parent.width - rightBound)

        width: Math.max(0, root.paperHeader ? rightBound - leftBound : parent.width - symmetricReserve * 2)
        x: root.paperHeader ? leftBound : Math.round((parent.width - width) / 2)
        anchors.verticalCenter: parent.verticalCenter
        spacing: root.materialHeader ? Theme.spacingXS : 1

        StyledText {
            width: parent.width
            text: root.title
            font.pixelSize: root.materialHeader ? Theme.fontSizeLarge : Theme.fontSizeMedium
            font.weight: root.materialHeader ? Theme.fontWeightMedium : Font.DemiBold
            color: Theme.surfaceText
            horizontalAlignment: root.paperHeader ? Text.AlignLeft : Text.AlignHCenter
            elide: Text.ElideRight
        }

        StyledText {
            width: parent.width
            visible: root.subtitle !== ""
            text: root.subtitle
            font.pixelSize: Theme.fontSizeSmall
            color: Theme.surfaceTextMedium
            horizontalAlignment: root.paperHeader ? Text.AlignLeft : Text.AlignHCenter
            elide: Text.ElideRight
        }
    }

    Row {
        id: rightStrip

        anchors.right: parent.right
        anchors.rightMargin: root.edgeInset
        anchors.verticalCenter: parent.verticalCenter
        spacing: root.materialHeader ? Theme.windowInset : Theme.spacingS

        Row {
            id: extraActionsHost

            anchors.verticalCenter: parent.verticalCenter
            spacing: root.materialHeader ? Theme.windowInset : Theme.spacingS
        }

        Row {
            id: trafficLights

            visible: !root.compositorDecorated && root.tahoeHeader
            anchors.verticalCenter: parent.verticalCenter
            spacing: 0

            HoverHandler {
                id: trafficHover
            }

            TrafficDot {
                visible: root.canMin
                activeColor: "#febc2e"
                glyph: "remove"
                revealed: trafficHover.hovered
                accessibleLabel: I18n.tr("Minimize", "window control button")
                onTriggered: root.controls.tryMinimize()
            }

            TrafficDot {
                visible: root.canMax
                activeColor: "#28c840"
                glyph: root.isMax ? "fullscreen_exit" : "add"
                revealed: trafficHover.hovered
                accessibleLabel: root.isMax ? I18n.tr("Restore", "Restore") : I18n.tr("Maximize", "window control button")
                onTriggered: root.controls.tryToggleMaximize()
            }

            TrafficDot {
                enabled: root.closeEnabled
                activeColor: "#ff5f57"
                glyph: "close"
                revealed: trafficHover.hovered
                accessibleLabel: I18n.tr("Close", "Close")
                onTriggered: root.closeRequested()
            }
        }

        Row {
            visible: !root.compositorDecorated && !root.tahoeHeader
            anchors.verticalCenter: parent.verticalCenter
            spacing: root.paperHeader ? Theme.spacingXS : (root.materialHeader ? Theme.windowInset : Theme.spacingS)

            HeaderWinButton {
                objectName: "minimizeWindow"
                visible: root.canMin
                iconName: "minimize"
                Accessible.name: I18n.tr("Minimize", "window control button")
                onClicked: root.controls.tryMinimize()
            }

            HeaderWinButton {
                objectName: "maximizeWindow"
                visible: root.canMax
                iconName: root.isMax ? "fullscreen_exit" : "fullscreen"
                Accessible.name: root.isMax ? I18n.tr("Restore", "Restore") : I18n.tr("Maximize", "window control button")
                onClicked: root.controls.tryToggleMaximize()
            }

            HeaderWinButton {
                objectName: "closeWindow"
                isClose: true
                enabled: root.closeEnabled
                iconName: "close"
                Accessible.name: I18n.tr("Close", "Close")
                onClicked: root.closeRequested()
            }
        }
    }

    Rectangle {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: Theme.dividerWidth
        visible: !root.collapsed && root.showBottomDivider && (root.adwaitaHeader || root.paperHeader)
        color: Theme.styleDividerColor
    }
}

import QtQuick
import Quickshell
import qs.Common
import qs.Modules
import qs.DCommon.Widgets

FloatingWindow {
    id: settingsModal

    property int currentTabIndex: 0
    property bool isCompactMode: width < SettingsMetrics.compactBreakpoint
    property bool menuVisible: false
    readonly property bool compactSearch: isCompactMode && menuVisible && content.searching

    function show() {
        visible = true;
    }

    function hide() {
        visible = false;
        sidebar.clearSearch();
    }

    function reveal(page, row) {
        currentTabIndex = page;
        sidebar.clearSearch();
        if (isCompactMode)
            menuVisible = false;
        content.revealRow(row);
    }

    onClosed: hide()

    WindowBlur {
        targetWindow: settingsModal
        blurEnabled: Theme.translucentWindows
        blurWidth: settingsModal.width
        blurHeight: settingsModal.height
    }

    title: I18n.tr("Files Settings", "settings window title")
    minimumSize: Qt.size(SettingsMetrics.windowMinWidth, SettingsMetrics.windowMinHeight)
    implicitWidth: screen ? Math.min(SettingsMetrics.windowWidth, screen.width - Theme.spacingXL * 2) : SettingsMetrics.windowWidth
    implicitHeight: screen ? Math.min(SettingsMetrics.windowHeight, screen.height - Theme.spacingXL * 2) : SettingsMetrics.windowHeight
    color: Theme.styleWindowSurface
    surfaceFormat.opaque: false
    visible: false

    onIsCompactModeChanged: menuVisible = false

    FocusScope {
        anchors.fill: parent
        focus: true

        readonly property bool isFloatingWindowSurface: true
        readonly property color surfaceColor: settingsModal.color

        LayoutMirroring.enabled: I18n.isRtl
        LayoutMirroring.childrenInherit: true

        Keys.onPressed: event => {
            if (event.key === Qt.Key_Escape) {
                if (!sidebar.clearSearch() && !sidebar.clearHighlight())
                    settingsModal.hide();
                event.accepted = true;
                return;
            }
            if (contentScope.activeFocus || !sidebar.visible)
                return;
            switch (event.key) {
            case Qt.Key_Down:
            case Qt.Key_J:
                sidebar.moveHighlight(1);
                break;
            case Qt.Key_Up:
            case Qt.Key_K:
                sidebar.moveHighlight(-1);
                break;
            case Qt.Key_Return:
            case Qt.Key_Enter:
                if (!sidebar.selectHighlighted())
                    return;
                break;
            default:
                return;
            }
            event.accepted = true;
        }

        Column {
            anchors.fill: parent
            spacing: 0

            StyleWindowHeader {
                id: header
                width: parent.width
                z: 10
                visible: !Theme.tahoeActive
                height: visible ? implicitHeight : 0
                controls: windowControls
                customHeader: true
                title: I18n.tr("Settings", "settings window header title")
                onCloseRequested: settingsModal.hide()

                DActionButton {
                    visible: settingsModal.isCompactMode
                    iconName: "menu"
                    buttonSize: Theme.buttonHeightXXS
                    Accessible.name: I18n.tr("Menu", "settings header button that shows the section list on narrow windows")
                    onClicked: settingsModal.menuVisible = !settingsModal.menuVisible
                }
            }

            Item {
                width: parent.width
                height: parent.height - header.height
                clip: true

                Rectangle {
                    anchors.fill: sidebar
                    anchors.margins: Theme.styleSidebarInset
                    visible: sidebar.visible && !settingsModal.compactSearch && !Theme.materialActive
                    radius: Theme.styleSidebarRadius
                    color: Theme.styleSidebarColor
                    border.width: Theme.tahoeActive ? Theme.outlineWidth : 0
                    border.color: Theme.styleBorderColor

                    Rectangle {
                        anchors.top: parent.top
                        anchors.bottom: parent.bottom
                        anchors.right: parent.right
                        width: Theme.dividerWidth
                        visible: Theme.adwaitaActive || Theme.paperActive
                        color: Theme.styleDividerColor
                    }
                }

                SettingsSidebar {
                    id: sidebar
                    anchors.left: parent.left
                    anchors.top: parent.top
                    anchors.bottom: settingsModal.compactSearch ? undefined : parent.bottom
                    height: settingsModal.compactSearch ? implicitHeight : undefined
                    width: settingsModal.isCompactMode ? parent.width : implicitWidth
                    visible: settingsModal.isCompactMode ? settingsModal.menuVisible : true
                    fieldOnly: settingsModal.compactSearch
                    currentIndex: settingsModal.currentTabIndex
                    matchCounts: content.matchCounts
                    onTabSelected: index => {
                        settingsModal.currentTabIndex = index;
                        sidebar.clearSearch();
                        if (settingsModal.isCompactMode)
                            settingsModal.menuVisible = false;
                    }
                    onSearchAccepted: content.pickFirst()
                }

                FocusScope {
                    id: contentScope

                    readonly property real paneInset: Theme.adwaitaActive ? 0 : SettingsMetrics.paneMargin

                    anchors.left: settingsModal.isCompactMode ? (settingsModal.menuVisible && !settingsModal.compactSearch ? sidebar.right : parent.left) : sidebar.right
                    anchors.right: parent.right
                    anchors.top: settingsModal.compactSearch ? sidebar.bottom : parent.top
                    anchors.topMargin: Theme.tahoeActive || Theme.paperActive ? Theme.spacingS : 0
                    anchors.bottom: parent.bottom
                    anchors.leftMargin: settingsModal.isCompactMode ? paneInset : (Theme.paperActive ? Theme.spacingS : 0)
                    anchors.rightMargin: paneInset
                    anchors.bottomMargin: paneInset

                    Rectangle {
                        anchors.fill: parent
                        radius: SettingsMetrics.paneRadius
                        color: Theme.tahoeActive ? "transparent" : SettingsMetrics.paneColor
                        border.width: Theme.paperActive ? Theme.outlineWidth : 0
                        border.color: Theme.styleBorderColor
                    }

                    SettingsContent {
                        id: content

                        anchors.fill: parent
                        anchors.leftMargin: SettingsMetrics.panePadding
                        anchors.rightMargin: SettingsMetrics.panePadding
                        currentIndex: settingsModal.currentTabIndex
                        hostWindow: settingsModal
                        searchQuery: sidebar.query
                        onResultPicked: (page, row) => settingsModal.reveal(page, row)
                    }
                }
            }
        }
        // Tahoe: floating top-right traffic lights with no reserved title bar strip (matches DMS Settings)
        MouseArea {
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: tahoeControls.left
            height: 14
            z: 1
            visible: Theme.tahoeActive
            onPressed: settingsModal.startWindowMove()
            onDoubleClicked: settingsModal.toggleWindowMaximize()
        }

        Row {
            id: tahoeControls
            visible: Theme.tahoeActive
            anchors.top: parent.top
            anchors.right: parent.right
            anchors.topMargin: 18
            anchors.rightMargin: 20
            spacing: 9
            z: 50

            HoverHandler {
                id: tahoeControlsHover
            }

            DActionButton {
                visible: windowControls.canMinimize
                buttonSize: 14
                iconSize: 9
                backgroundColor: "#febc2e"
                iconColor: tahoeControlsHover.hovered ? Qt.rgba(0, 0, 0, 0.72) : "transparent"
                iconName: "minimize"
                Accessible.name: I18n.tr("Minimize", "window control button")
                onClicked: windowControls.tryMinimize()
            }

            DActionButton {
                visible: windowControls.canMaximize
                buttonSize: 14
                iconSize: 9
                backgroundColor: "#28c840"
                iconColor: tahoeControlsHover.hovered ? Qt.rgba(0, 0, 0, 0.72) : "transparent"
                iconName: settingsModal.maximized ? "fullscreen_exit" : "fullscreen"
                Accessible.name: settingsModal.maximized ? I18n.tr("Restore", "Restore") : I18n.tr("Maximize", "window control button")
                onClicked: windowControls.tryToggleMaximize()
            }

            DActionButton {
                buttonSize: 14
                iconSize: 9
                backgroundColor: "#ff5f57"
                iconColor: tahoeControlsHover.hovered ? Qt.rgba(0, 0, 0, 0.72) : "transparent"
                iconName: "close"
                Accessible.name: I18n.tr("Close", "Close")
                onClicked: settingsModal.hide()
            }
        }
    }

    function startWindowMove() {
        windowControls.tryStartMove();
    }

    function toggleWindowMaximize() {
        windowControls.tryToggleMaximize();
    }

    FloatingWindowControls {
        id: windowControls
        customHeader: true
        targetWindow: settingsModal
    }

    Toast {
        anchors.fill: parent
        z: 102
    }
}

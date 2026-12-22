pragma ComponentBehavior: Bound

import QtQuick
import qs.Common
import qs.DCommon.Widgets

OverlayDialog {
    id: overlay

    readonly property bool vimKeys: SettingsData.vimKeys

    title: I18n.tr("Keyboard shortcuts", "overlay listing every keyboard shortcut")
    maximumWidth: Theme.dialogMaxWidth

    Shortcut {
        enabled: overlay.visible
        sequences: Shortcuts.entries.find(entry => entry.id === "shortcuts").keys
        onActivated: overlay.close()
    }

    DFlickable {
        width: parent.width
        height: Math.min(contentHeight, overlay.height / 2)
        contentHeight: groups.implicitHeight
        clip: true

        Column {
            id: groups

            width: parent.width
            spacing: Theme.spacingL

            Repeater {
                model: Shortcuts.groups

                Column {
                    id: group

                    required property var modelData

                    width: groups.width
                    spacing: Theme.spacingXS

                    StyledText {
                        text: group.modelData.label
                        color: Theme.materialActive ? Theme.primary : Theme.surfaceText
                        font.pixelSize: Theme.fontSizeSmall
                        font.weight: Theme.materialActive ? Theme.fontWeightMedium : Font.Bold
                    }

                    Rectangle {
                        width: group.width
                        height: entriesCol.implicitHeight
                        radius: Theme.styleBoxedGroups ? Theme.styleCardRadius : 0
                        color: Theme.styleBoxedGroups ? Theme.styleCardColor : "transparent"
                        border.width: Theme.styleBoxedGroups ? Theme.outlineWidth : 0
                        border.color: Theme.styleBorderColor

                        Column {
                            id: entriesCol

                            width: parent.width

                            Repeater {
                                model: Shortcuts.inGroup(group.modelData.id, overlay.vimKeys)

                                Item {
                                    id: entry

                                    required property var modelData
                                    required property int index

                                    readonly property var groupEntries: Shortcuts.inGroup(group.modelData.id, overlay.vimKeys)

                                    width: entriesCol.width
                                    height: Math.max(keys.implicitHeight, label.implicitHeight) + (Theme.styleBoxedGroups ? Theme.spacingS * 2 : Theme.spacingXXS)

                                    StyledText {
                                        id: label

                                        anchors.left: parent.left
                                        anchors.leftMargin: Theme.styleBoxedGroups ? Theme.spacingM : 0
                                        anchors.right: keys.left
                                        anchors.rightMargin: Theme.spacingM
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: entry.modelData.label
                                        color: Theme.surfaceText
                                        font.pixelSize: Theme.fontSizeSmall
                                        elide: Text.ElideRight
                                    }

                                    Row {
                                        id: keys

                                        anchors.right: parent.right
                                        anchors.rightMargin: Theme.styleBoxedGroups ? Theme.spacingM : 0
                                        anchors.verticalCenter: parent.verticalCenter
                                        spacing: Theme.spacingXXS

                                        Repeater {
                                            model: Shortcuts.keysFor(entry.modelData, overlay.vimKeys)

                                            DKeycap {
                                                required property string modelData

                                                text: modelData
                                            }
                                        }
                                    }

                                    Rectangle {
                                        visible: Theme.styleBoxedGroups && entry.index < entry.groupEntries.length - 1
                                        anchors.bottom: parent.bottom
                                        anchors.left: parent.left
                                        anchors.right: parent.right
                                        anchors.leftMargin: Theme.tahoeActive ? Theme.spacingM : Theme.outlineWidth
                                        anchors.rightMargin: Theme.tahoeActive ? Theme.spacingM : Theme.outlineWidth
                                        height: Theme.dividerWidth
                                        color: Theme.styleDividerColor
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    DToggle {
        width: parent.width
        text: I18n.tr("Vim keys", "toggle label for vim style navigation")
        description: I18n.tr("h j k l move, / searches and letters run commands instead of jumping to a name.", "vim keys toggle description")
        checked: SettingsData.vimKeys
        onToggled: checked => SettingsData.vimKeys = checked
    }

    actions: [
        TextButton {
            text: I18n.tr("Close", "dialog button dismissing a dialog")
            onClicked: overlay.close()
        }
    ]
}

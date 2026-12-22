import QtQuick
import qs.Common
import qs.DCommon.Widgets

Item {
    id: root

    readonly property bool isSettingsSectionLabel: true

    property string text: ""

    Accessible.role: Accessible.StaticText
    Accessible.name: text

    width: parent?.width ?? 0
    height: label.implicitHeight + SettingsMetrics.sectionLabelTopGap + SettingsMetrics.sectionLabelBottomGap

    StyledText {
        id: label
        anchors.left: parent.left
        anchors.leftMargin: Theme.tahoeActive ? Theme.spacingM : 0
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: (SettingsMetrics.sectionLabelTopGap - SettingsMetrics.sectionLabelBottomGap) / 2
        text: root.text
        font.pixelSize: Theme.tahoeActive ? Theme.fontSizeSmall : Theme.fontSizeMedium
        font.weight: Theme.materialActive ? Theme.fontWeightMedium : Font.Bold
        color: Theme.materialActive ? Theme.primary : Theme.surfaceText
        wrapMode: Text.WordWrap
        horizontalAlignment: Text.AlignLeft
    }

    Rectangle {
        visible: Theme.paperActive
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.bottomMargin: Theme.spacingXS
        height: Theme.dividerWidth
        color: Theme.styleDividerColor
    }
}

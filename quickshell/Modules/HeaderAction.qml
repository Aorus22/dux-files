import QtQuick
import qs.Common
import qs.DCommon.Widgets

Item {
    id: headerAction

    property string label: ""
    property string iconName: ""
    property bool compact: false
    property color containerColor: Theme.materialActive ? Theme.secondaryContainer : Theme.styleControlColor
    property color contentColor: Theme.materialActive ? Theme.onSecondaryContainer : Theme.surfaceText

    signal triggered

    implicitWidth: compact ? iconButton.width : textButton.implicitWidth
    implicitHeight: Theme.buttonHeightXS

    DButton {
        id: textButton

        visible: !headerAction.compact
        text: headerAction.label
        iconName: headerAction.iconName
        buttonHeight: Theme.buttonHeightXS
        shape: Theme.adwaitaActive || Theme.paperActive ? "square" : "round"
        radius: Theme.tahoeActive ? buttonHeight / 2 : (Theme.adwaitaActive || Theme.paperActive ? Theme.styleControlRadius : buttonHeight / 2)
        border.width: Theme.paperActive ? Theme.outlineWidth : 0
        border.color: Theme.styleBorderColor
        backgroundColor: headerAction.containerColor
        textColor: headerAction.contentColor
        onClicked: headerAction.triggered()
    }

    DActionButton {
        id: iconButton

        visible: headerAction.compact
        buttonSize: Theme.buttonHeightXS
        circular: Theme.materialActive || Theme.tahoeActive
        radius: Theme.tahoeActive ? buttonSize / 2 : (Theme.adwaitaActive || Theme.paperActive ? Theme.styleControlRadius : buttonSize / 2)
        border.width: Theme.paperActive ? Theme.outlineWidth : 0
        border.color: Theme.styleBorderColor
        iconName: headerAction.iconName
        iconSize: Theme.iconSizeMedium
        iconColor: headerAction.contentColor
        backgroundColor: headerAction.containerColor
        tooltipText: headerAction.label
        onClicked: headerAction.triggered()
    }
}

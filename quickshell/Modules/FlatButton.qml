import QtQuick
import qs.Common
import qs.DCommon.Widgets

DActionButton {
    id: btn

    focusPolicy: Qt.TabFocus
    buttonSize: FilesMetrics.topbarControlSize
    iconSize: Theme.iconSizeMedium
    iconColor: Theme.surfaceText
    circular: Theme.materialActive || Theme.tahoeActive
    radius: Theme.tahoeActive ? buttonSize / 2 : (Theme.adwaitaActive || Theme.paperActive ? Theme.styleControlRadius : buttonSize / 2)
    border.width: Theme.paperActive && backgroundColor.a > 0 ? Theme.outlineWidth : 0
    border.color: Theme.styleBorderColor
}

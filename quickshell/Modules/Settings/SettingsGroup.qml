import QtQuick
import qs.Common

Item {
    id: root

    default property alias rows: column.data

    width: parent?.width ?? 0
    implicitHeight: column.implicitHeight
    height: implicitHeight

    Column {
        id: column

        width: parent.width
        spacing: Theme.styleCardGap
    }

    Rectangle {
        anchors.fill: parent
        z: 2
        visible: Theme.styleBoxedGroups && column.implicitHeight > 0
        color: "transparent"
        radius: Theme.styleCardRadius
        border.width: Theme.outlineWidth
        border.color: Theme.styleBorderColor
    }
}

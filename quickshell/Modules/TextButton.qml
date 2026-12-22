import QtQuick
import qs.Common
import qs.DCommon.Widgets

DButton {
    variant: "text"
    shape: Theme.adwaitaActive || Theme.paperActive ? "square" : "round"
    radius: Theme.tahoeActive ? buttonHeight / 2 : (Theme.adwaitaActive || Theme.paperActive ? Theme.styleControlRadius : buttonHeight / 2)
}

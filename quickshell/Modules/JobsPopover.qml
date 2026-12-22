pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import qs.Common
import qs.Services
import qs.DCommon.Common as DC
import qs.DCommon.Widgets

Popup {
    id: root

    width: FilesMetrics.popoverWidth
    margins: 0
    padding: Theme.spacingL
    modal: false
    focus: false
    closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutsideParent

    background: Item {
        Rectangle {
            anchors.fill: parent
            anchors.leftMargin: Theme.styleShadowOffset
            anchors.topMargin: Theme.styleShadowOffset
            anchors.rightMargin: -Theme.styleShadowOffset
            anchors.bottomMargin: -Theme.styleShadowOffset
            visible: Theme.paperActive
            radius: Theme.styleMenuRadius
            color: Theme.withAlpha(Theme.surfaceText, Theme.isLightMode ? 0.14 : 0.35)
        }

        DC.ElevationShadow {
            anchors.fill: parent
            level: Theme.elevationLevel2
            fallbackOffset: Theme.spacingXS
            targetRadius: Theme.styleMenuRadius
            targetColor: Theme.stylePopupColor
            borderColor: Theme.materialActive ? Theme.outlineMedium : Theme.styleBorderColor
            borderWidth: Theme.materialActive ? Theme.layerOutlineWidth : Theme.outlineWidth
            shadowEnabled: Theme.elevationEnabled && SettingsData.popoutElevationEnabled && !Theme.paperActive
        }
    }

    contentItem: Loader {
        active: root.visible
        sourceComponent: Column {
            spacing: Theme.spacingM

            StyledText {
                text: I18n.tr("File operations", "jobs popover header")
                color: Theme.materialActive ? Theme.primary : Theme.surfaceText
                font.pixelSize: Theme.fontSizeMedium
                font.weight: Theme.materialActive ? Theme.fontWeightMedium : Font.Bold
            }

            Repeater {
                model: FileOpsService.jobs

                JobRow {
                    required property var modelData
                    width: root.availableWidth
                    job: modelData
                }
            }

            StyledText {
                visible: FileOpsService.jobs.length === 0
                text: I18n.tr("Nothing is running", "jobs popover empty state")
                color: Theme.surfaceVariantText
                font.pixelSize: Theme.fontSizeSmall
            }
        }
    }
}

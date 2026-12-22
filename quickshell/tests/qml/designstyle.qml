pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import qs.Common
import qs.Services
import qs.DCommon.Common as DC
import qs.Modules
import qs.DCommon.Design

ShellRoot {
    id: fixture

    readonly property var log: Log.scoped("fixture")
    property int failures: 0

    function check(label, actual, expected) {
        const ok = JSON.stringify(actual) === JSON.stringify(expected);
        if (!ok) {
            failures++;
            log.error(`FAIL ${label}: got ${JSON.stringify(actual)} want ${JSON.stringify(expected)}`);
            return;
        }
        log.info(`ok ${label}`);
    }

    function finish() {
        if (failures === 0)
            log.info("FIXTURE PASS");
        Qt.callLater(Qt.quit);
    }

    TabRow {
        id: tabs

        width: 480
        tabs: ["Home", "Documents", "Pictures"]
        currentIndex: 1
    }

    FilesTopbar {
        id: topbar

        width: 640
        currentPath: "/tmp/example"
    }

    QtObject {
        id: fakeControls

        readonly property bool canMinimize: true
        readonly property bool canMaximize: true
        readonly property var targetWindow: null
        function tryStartMove() {}
        function tryToggleMaximize() {}
        function tryMinimize() {}
    }

    StyleWindowHeader {
        id: header

        width: 640
        controls: fakeControls
        title: "Documents"
    }

    Component.onCompleted: {
        DC.Style.theme = Theme;
        DC.Style.settings = SettingsData;
        DC.I18n.backend = I18n;
        DC.Paths.backend = Paths;
        DC.Log.backend = Log;
        DC.Host.session = SessionService;
        DC.Host.cache = CacheData;
        DC.Host.ownWindowDecorations = true;

        check("default designStyle is material", Theme.designStyle, "material");
        check("DC.Style.theme exposes designStyle", DC.Style.theme.designStyle, "material");

        const snapshots = {};
        const styles = ["adwaita", "material", "tahoe", "paper"];
        for (const mode of ["dark", "light"]) {
            SettingsData.themeMode = mode;
            snapshots[mode] = {};
            for (const style of styles) {
                Theme.applyDmsSettings(JSON.stringify({
                    "designStyleMode": style,
                    "macTahoeUiEnabled": true,
                    "paperModeEnabled": true
                }));
                check(`${mode} ${style} active flag matches`, [Theme.designStyle, Theme.adwaitaActive, Theme.materialActive, Theme.tahoeActive, Theme.paperActive, Theme.macTahoeActive], [style, style === "adwaita", style === "material", style === "tahoe", style === "paper", style === "tahoe"]);
                snapshots[mode][style] = [Theme.stylePaneRadius, Theme.styleDialogRadius, Theme.styleTabRadius, Theme.styleSidebarColor.toString(), Theme.stylePaneColor.toString(), Theme.styleBorderColor.toString()];
            }
            const full = { designStyleMode: "tahoe", macTahoeWindowStyle: "full_glass", blurEnabled: true, glassWindowOpacity: 0.15 };
            Theme.applyDmsSettings(JSON.stringify(full));
            check(mode + " full glass keeps a single translucent layer", [Theme.stylePaneColor.a, Math.round(Theme.styleWindowSurface.a * 100), Theme.translucentWindows], [0, 15, true]);
            const clear = Theme.styleControlColor.a;
            full.macTahoeAppearance = "tinted";
            full.macTahoeAccentStyle = "tonal";
            full.macTahoeWindowStyle = "sidebar";
            Theme.applyDmsSettings(JSON.stringify(full));
            check(mode + " tinted sidebar with tonal controls", [Theme.stylePaneColor.a > 0.9, Theme.styleControlColor.a > clear, DesignSystem.tahoeSemantic], [true, true, false]);
            Theme.applyDmsSettings('{"designStyleMode":"tahoe","macTahoeWindowStyle":"full_glass"}');
            check(mode + " omitted options reset to defaults", [Theme.styleWindowSurface.a, DesignSystem.tahoeTinted, DesignSystem.tahoeSemantic], [1, false, true]);
            const unique = new Set(styles.map(s => JSON.stringify(snapshots[mode][s]))).size;
            check(`${mode} mode produces four distinct style palettes`, unique, 4);
        }

        // State survives live style switches
        tabs.currentIndex = 2;
        topbar.currentPath = "/home/user/notes";
        for (const style of styles) {
            Theme.applyDmsSettings(JSON.stringify({
                "designStyleMode": style
            }));
        }
        check("live switch preserves active tab and path", [tabs.currentIndex, topbar.currentPath, tabs.tabs.length], [2, "/home/user/notes", 3]);

        // Legacy flag fallbacks when designStyleMode is omitted
        Theme.applyDmsSettings(JSON.stringify({
            "paperModeEnabled": true,
            "macTahoeUiEnabled": true
        }));
        check("legacy paperModeEnabled wins over macTahoeUiEnabled", Theme.designStyle, "paper");

        Theme.applyDmsSettings(JSON.stringify({
            "paperModeEnabled": false,
            "macTahoeUiEnabled": true
        }));
        check("legacy macTahoeUiEnabled activates tahoe", [Theme.designStyle, Theme.macTahoeActive], ["tahoe", true]);

        Theme.applyDmsSettings("{invalid json");
        check("invalid json falls back to material", Theme.designStyle, "material");

        // Header geometry adapts to style with ownWindowDecorations
        Theme.applyDmsSettings(JSON.stringify({
            "designStyleMode": "tahoe"
        }));
        check("tahoe header is visible and sized", header.implicitHeight > 0, true);
        Theme.applyDmsSettings(JSON.stringify({
            "designStyleMode": "adwaita"
        }));
        check("adwaita header is visible and sized", header.implicitHeight > 0, true);
        Theme.applyDmsSettings(JSON.stringify({
            "designStyleMode": "paper"
        }));
        check("paper header is visible and sized", header.implicitHeight > 0, true);
        Theme.applyDmsSettings(JSON.stringify({
            "designStyleMode": "material"
        }));
        check("material header is visible and sized", header.implicitHeight > 0, true);

        finish();
    }
}

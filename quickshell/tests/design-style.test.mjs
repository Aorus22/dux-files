import assert from "node:assert/strict";
import test from "node:test";
import vm from "node:vm";
import { source } from "./qml-script.mjs";

const ctx = vm.createContext({});
vm.runInContext(source("../Common/DesignStyle.js").replace(/^\.pragma.*$/gm, ""), ctx);
const design = vm.runInContext(
    "({STYLES, normalize, resolve, paneRadius, cardGap, usesBoxedGroups, usesGlass, usesNotebookTabs})",
    ctx
);

test("normalize accepts the four styles regardless of case and whitespace", () => {
    assert.equal(design.normalize("adwaita"), "adwaita");
    assert.equal(design.normalize(" MATERIAL "), "material");
    assert.equal(design.normalize("Tahoe"), "tahoe");
    assert.equal(design.normalize("Paper\n"), "paper");
    assert.equal(design.normalize("unknown"), "");
    assert.equal(design.normalize(""), "");
    assert.equal(design.normalize(null), "");
    assert.equal(design.normalize(42), "");
});

test("explicit designStyleMode takes priority over legacy flags", () => {
    assert.equal(design.resolve({ designStyleMode: "adwaita", paperModeEnabled: true, macTahoeUiEnabled: true }), "adwaita");
    assert.equal(design.resolve({ designStyleMode: "material", macTahoeUiEnabled: true }), "material");
    assert.equal(design.resolve({ designStyleMode: "tahoe", paperModeEnabled: true }), "tahoe");
    assert.equal(design.resolve({ designStyleMode: "paper", macTahoeUiEnabled: false }), "paper");
});

test("absent or invalid designStyleMode falls back to legacy flags with paper winning", () => {
    assert.equal(design.resolve({ paperModeEnabled: true, macTahoeUiEnabled: true }), "paper");
    assert.equal(design.resolve({ paperModeEnabled: false, macTahoeUiEnabled: true }), "tahoe");
    assert.equal(design.resolve({ designStyleMode: "bogus", macTahoeUiEnabled: true }), "tahoe");
    assert.equal(design.resolve({ designStyleMode: "", paperModeEnabled: true }), "paper");
    assert.equal(design.resolve({ paperModeEnabled: false, macTahoeUiEnabled: false }), "material");
    assert.equal(design.resolve({}), "material");
    assert.equal(design.resolve(null), "material");
});

test("file pane geometry and tab treatment follow the selected style", () => {
    assert.equal(design.STYLES.map(s => design.paneRadius(s, 12)).join(","), "0,12,18,4");
    assert.equal(design.usesGlass("tahoe"), true);
    assert.equal(design.usesGlass("adwaita"), false);
    assert.equal(design.usesNotebookTabs("paper"), true);
    assert.equal(design.usesNotebookTabs("material"), false);
    assert.equal(design.usesBoxedGroups("adwaita"), true);
    assert.equal(design.usesBoxedGroups("tahoe"), true);
    assert.equal(design.usesBoxedGroups("paper"), true);
    assert.equal(design.usesBoxedGroups("material"), false);
    assert.equal(design.cardGap("adwaita", 2), 0);
    assert.equal(design.cardGap("material", 2), 2);
});

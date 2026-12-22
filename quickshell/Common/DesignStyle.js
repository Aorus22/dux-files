.pragma library

var STYLES = ["adwaita", "material", "tahoe", "paper"];

function normalize(value) {
    if (typeof value !== "string")
        return "";
    var lower = value.trim().toLowerCase();
    return STYLES.indexOf(lower) >= 0 ? lower : "";
}

function resolve(data) {
    if (!data || typeof data !== "object")
        return "material";
    var explicit = normalize(data.designStyleMode);
    if (explicit !== "")
        return explicit;
    if (Boolean(data.paperModeEnabled))
        return "paper";
    if (Boolean(data.macTahoeUiEnabled))
        return "tahoe";
    return "material";
}

function paneRadius(style, fallback) {
    switch (style) {
    case "tahoe":
        return 18;
    case "adwaita":
        return 0;
    case "paper":
        return 4;
    default:
        return fallback;
    }
}

function cardGap(style, fallback) {
    switch (style) {
    case "tahoe":
    case "adwaita":
    case "paper":
        return 0;
    default:
        return fallback;
    }
}

function toastRadius(style, fallback) {
    switch (style) {
    case "tahoe":
    case "adwaita":
        return 999;
    case "paper":
        return 3;
    default:
        return fallback;
    }
}

function usesBoxedGroups(style) {
    return style === "adwaita" || style === "tahoe" || style === "paper";
}

function usesGlass(style) {
    return style === "tahoe";
}

function usesNotebookTabs(style) {
    return style === "paper";
}

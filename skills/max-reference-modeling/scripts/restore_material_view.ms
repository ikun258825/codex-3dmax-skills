-- Run in a perspective/camera viewport after saving the scene.
-- This changes display preferences and clears selection. It never saves a file.
(
    local issues = #()
    local vs = undefined
    try (displayColor.shaded = #material) catch (append issues "material color source")
    try (viewport.setRenderLevel #smoothhighlights) catch (append issues "smooth shading")
    try (viewport.setShowEdgeFaces false) catch (append issues "edged faces")
    try (vs = NitrousGraphicsManager.GetActiveViewportSetting()) catch ()
    if vs == undefined then (
        append issues "active Nitrous settings unavailable"
    ) else (
        try (vs.VisualStyleMode = #Shaded) catch (append issues "visual style")
        try (vs.OverrideMaterialOption = #None) catch (append issues "material override")
        try (vs.ShowMaterialOption = #Shaded) catch (append issues "material display")
    )
    clearSelection()
    completeRedraw()
    format "Material view | displayColor.shaded=% | selected=% | check manually: %\n" displayColor.shaded selection.count issues
    issues
)

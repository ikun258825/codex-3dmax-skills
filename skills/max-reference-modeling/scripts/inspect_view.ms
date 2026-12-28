-- Inspect the open scene. Prints to the Listener and returns key/value pairs.
-- Does not load, select, update, render or save. "unavailable" needs a manual check.
(
    local info = #()
    fn record rows label value = (
        append rows #(label,value)
        format "% = %\n" label value
    )
    local file = maxFilePath + maxFileName
    record info "host" (maxVersion())
    record info "scene" file
    record info "savedVersion" (try (if maxFileName == "" then "unsaved" else getMAXFileVersionData file) catch ("unavailable"))
    record info "geometry" geometry.count
    record info "selected" selection.count
    for i = 1 to (amin selection.count 5) do (
        local n = selection[i]
        local mat = try (n.material) catch (undefined)
        local summary = if mat == undefined then "none" else #(mat.name,classOf mat)
        record info ("selectedNode" + (i as string)) #(n.name,classOf n,isGroupHead n,n.isFrozen,summary)
    )
    record info "shadedColor" (try (displayColor.shaded) catch ("unavailable"))
    record info "viewportType" (try (viewport.getType()) catch ("unavailable"))
    record info "activeViewID" (try (viewport.activeViewportId) catch ("unavailable"))
    record info "activeCamera" (try (local c = viewport.getCamera(); if c == undefined then "none" else c.name) catch ("unavailable"))
    record info "edges" (try (viewport.getShowEdgeFaces()) catch ("unavailable"))
    record info "style_override_material" (try (
        local v = NitrousGraphicsManager.GetActiveViewportSetting()
        #(v.VisualStyleMode,v.OverrideMaterialOption,v.ShowMaterialOption)
    ) catch ("unavailable"))
    record info "renderTimeType" (try (if rendTimeType == undefined then "unavailable" else rendTimeType) catch ("unavailable"))
    record info "renderUsesActiveView" (try (rendUseActiveView) catch ("unavailable"))
    record info "renderViewID" (try (rendViewID) catch ("unavailable"))
    local target = try (if rendUseActiveView then viewport.activeViewportId else rendViewID) catch (undefined)
    local view = "unresolved - check F10"
    for i = 1 to viewport.numViews do (
        local row = try (
            local cam = viewport.getCamera index:i
            local camName = if cam == undefined then "none" else cam.name
            #(viewport.getID i,viewport.getType index:i,camName)
        ) catch (undefined)
        if row != undefined do (
            record info ("viewport" + (i as string)) row
            if row[1] == target do view = row
        )
    )
    record info "renderViewport" view
    record info "renderer" (try (classOf renderers.current) catch ("unavailable"))
    record info "size" #(renderWidth,renderHeight,renderPixelAspect)
    record info "range_fps" #(animationRange,frameRate)
    record info "missingPlugins" (try (SceneMissingPlugIns.GetMissingPlugInCount()) catch ("unavailable"))
    record info "missingLegacy" (try (SceneConverter.GetMissingLegacyAssetsName()) catch ("unavailable"))
    record info "missingRenderers" (try ((getClassInstances Missing_Renderer).count) catch ("unavailable"))
    info
)

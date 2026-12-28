/* Local 3ds Max 2024 repair entry. Uses only built-in Scanline classes.
   Original MAX files are preserved. Fixed files are saved beside this script.
*/
global Student2024Repair
struct Student2024RepairData
(
 base,
 sources = #("B1_布艺灯罩_2024_R4.max", "B2_手冲壶_2024_R4.max", "B3_冷萃咖啡套装_2024_R4.max", "B4_螺旋棱玻璃瓶_2024_R4.max", "B5_易拉罐白模_2024_R4.max"),
 labels = #("B1_布艺灯罩", "B2_手冲壶", "B3_冷萃咖啡套装", "B4_螺旋棱玻璃瓶", "B5_易拉罐白模"),

 fn detectCurrent =
 (
  if getNodeByName "Linen_Shade_Final" != undefined then 1
  else if getNodeByName "Kettle_Body_And_LoftSpout_Union" != undefined then 2
  else if getNodeByName "Bottle_250ml_Lathe_Wall2p5" != undefined then 3
  else if getNodeByName "Bottle_Eight_Ribs_Twist_Shell" != undefined then 4
  else if getNodeByName "Can_Body_Lathe_ConcaveBase" != undefined then 5
  else 0
 ),

 fn replaceRendererInstance old =
 (
  local changes = 0
  for dep in refs.dependents old do
  (
   for i = 1 to refs.getNumRefs dep do
   (
    if refs.getReference dep i == old do
    (
     refs.replaceReference dep i (Default_Scanline_Renderer())
     changes += 1
    )
   )
  )
  changes
 ),

 fn repairCurrent idx showResult:true =
 (
  if idx < 1 or idx > 5 do throw "没有识别到本次五项作业。"
  local cam = getNodeByName "Camera_Final"
  if cam == undefined do throw "本场景缺少最终相机，已停止，未覆盖原文件。"
  local before = SceneConverter.GetMissingLegacyAssetsName()
  local rendererChanges = 0
  for old in getClassInstances Missing_Renderer do rendererChanges += replaceRendererInstance old
  -- A renderer can be registered in some installations and missing in others.
  for cls in RendererClass.classes where matchPattern (cls as string) pattern:"*Arnold*" ignoreCase:true do
  (
   for old in getClassInstances cls do rendererChanges += replaceRendererInstance old
  )
  renderers.production = Default_Scanline_Renderer()
  renderers.activeShade = Default_Scanline_Renderer()
  renderers.medit = Default_Scanline_Renderer()
  renderers.current = renderers.production
  renderers.current.autoReflectLevels = 6

  local outputDir = base + "本机修复成品\\"
  makeDir outputDir all:true
  local assets = #()
  for tex in getClassInstances Bitmaptexture do
  (
   local leaf = filenameFromPath tex.filename
   local candidates = #(base + leaf, base + "maps\\" + leaf, mapPaths.getFullFilePath tex.filename)
   local found = undefined
   for candidate in candidates where found == undefined and candidate != undefined and candidate != "" do
    if doesFileExist candidate do found = candidate
   if found == undefined do throw ("找不到贴图 " + leaf + "。请将压缩包完整解压后再运行。")
   local destination = outputDir + leaf
   if not pathConfig.pathsResolveEquivalent found destination do
    (dotNetClass "System.IO.File").Copy found destination true
   tex.filename = destination
   appendIfUnique assets destination
  )
  pathConfig.sessionPaths.add #map outputDir
  units.SystemType = #Millimeters
  units.SystemScale = 1
  units.DisplayType = #Metric
  units.MetricType = #Millimeters
  renderWidth = 1920
  renderHeight = 1440
  renderPixelAspect = 1
  rendSaveFile = false
  rendOutputFilename = ""
  viewport.setCamera cam
  clearSelection()
  setUserProp cam "DeliveryRevision" "R4_LOCAL_RELINK_AND_RENDERER_REPAIR"
  local outputPath = outputDir + labels[idx] + "_2024_本机修复.max"
  if doesFileExist outputPath do
  (
   local stamp = (dotNetClass "System.DateTime").Now.ToString "yyyyMMdd_HHmmss_fff"
   outputPath = outputDir + labels[idx] + "_2024_本机修复_" + stamp + ".max"
  )
  if not saveMaxFile outputPath quiet:true do throw "本机另存失败，未重置当前场景。"
  resetMaxFile #noPrompt
  if not loadMaxFile outputPath quiet:true useFileUnits:true do throw "修复文件重新打开失败。"
  local missing = SceneConverter.GetMissingLegacyAssetsName()
  local missingCount = SceneMissingPlugIns.GetMissingPlugInCount()
  if missing.count != 0 or missingCount != 0 do throw ("重开后仍有缺失插件：" + (missing as string))
  for tex in getClassInstances Bitmaptexture do
   if not doesFileExist (mapPaths.getFullFilePath tex.filename) do throw ("重开后仍找不到贴图：" + tex.filename)
  SceneConverter.visible = false
  viewport.setCamera (getNodeByName "Camera_Final")
  redrawViews()
  local reportPath = outputDir + labels[idx] + "_本机检查.txt"
  local report = createFile reportPath encoding:#utf8
  format "文件：%\n软件：%\n修复前缺失名称：%\n替换隐藏渲染器引用：%\n重开后缺失插件计数：%\n渲染器：%\n贴图：%\n" outputPath (maxVersion()) before rendererChanges missingCount (classOf renderers.current) assets to:report
  close report
  if showResult do messageBox ("已修复、另存并重新打开：\n" + outputPath + "\n\n缺失插件：0。按 F9 渲染。") title:"本机修复完成"
  outputPath
 ),

 fn openAndRepair idx showResult:true =
 (
  local source = base + sources[idx]
  if not doesFileExist source do throw ("未找到配套MAX：" + sources[idx] + "。请完整解压。")
  -- Preserve any unsaved work before opening the packaged scene.
  if getSaveRequired() and not checkForSave() do return false
  pathConfig.sessionPaths.add #map base
  pathConfig.sessionPaths.add #map (base + "maps\\")
  if not loadMaxFile source quiet:true useFileUnits:true do throw "配套工程打开失败。"
  repairCurrent idx showResult:showResult
 )
)
Student2024Repair = Student2024RepairData base:(getFilenamePath (getSourceFileName()))

try(destroyDialog Student2024RepairDialog)catch()
rollout Student2024RepairDialog "2024作业：打开并修复" width:380 height:278
(
 label help1 "完整解压后，在这里打开作业。会另存到“本机修复成品”。" align:#left
 button currentBtn "修复当前已打开的作业" width:350 height:34
 button b1 "打开并修复 B1 布艺灯罩" width:350
 button b2 "打开并修复 B2 手冲壶" width:350
 button b3 "打开并修复 B3 冷萃咖啡套装" width:350
 button b4 "打开并修复 B4 螺旋棱玻璃瓶" width:350
 button b5 "打开并修复 B5 易拉罐白模" width:350
 label help2 "完成后按 F9。原MAX不会被覆盖。" align:#left
 fn runRepair idx current:false =
 (
  try
  (
   if current then Student2024Repair.repairCurrent idx
   else Student2024Repair.openAndRepair idx
  )
  catch(messageBox (getCurrentException()) title:"修复未完成")
 )
 on currentBtn pressed do runRepair (Student2024Repair.detectCurrent()) current:true
 on b1 pressed do runRepair 1
 on b2 pressed do runRepair 2
 on b3 pressed do runRepair 3
 on b4 pressed do runRepair 4
 on b5 pressed do runRepair 5
)
createDialog Student2024RepairDialog

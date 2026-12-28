-- Static model-only import for 3ds Max 2018 and later.
-- Keep model_geometry.bin beside this script. Run in an EMPTY scene.
(
 local baseDir=getFilenamePath (getSourceFileName())
 local dataPath=baseDir+"model_geometry.bin"
 if objects.count>0 then (
  messageBox "Please save your current scene and start an empty scene, then run this script again." title:"Model import"
 ) else (
  local f=undefined
  local built=#()
  try (
   if not doesFileExist dataPath do throw "model_geometry.bin must be beside this script. Extract the entire ZIP first."
   f=fopen dataPath "rb"
   if readLong f != 20181116 do throw "Invalid model data."
   local count=readLong f
   if count<1 or count>100000 do throw "Invalid object count."
   units.SystemType=#millimeters
   units.SystemScale=1
   units.DisplayType=#metric
   units.MetricType=#millimeters
   with redraw off with undo off (
    for k=1 to count do (
     local nm=readString f
     local cat=readString f
     local nv=readLong f
     local nf=readLong f
     if nv<1 or nv>1000000 or nf<1 or nf>2000000 do throw "Invalid mesh counts."
     local verts=#()
     verts.count=nv
     for i=1 to nv do (
      local vx=readFloat f
      local vy=readFloat f
      local vz=readFloat f
      verts[i]=[vx,vy,vz]
     )
     local faces=#()
     local smooth=#()
     local edges=#()
     local normals=#()
     faces.count=nf; smooth.count=nf; edges.count=nf; normals.count=nf
     for i=1 to nf do (
      local a=readLong f
      local b=readLong f
      local c=readLong f
      faces[i]=[a,b,c]
      smooth[i]=readLong f
      local e1=readByte f
      local e2=readByte f
      local e3=readByte f
      edges[i]=[e1,e2,e3]
      local ns=#()
      for j=1 to 3 do (
       local nx=readFloat f
       local ny=readFloat f
       local nz=readFloat f
       append ns [nx,ny,nz]
      )
      normals[i]=ns
     )
     local n=mesh name:nm vertices:verts faces:faces
     append built n
     for i=1 to nf do (
      setFaceSmoothGroup n i smooth[i]
      for j=1 to 3 do setEdgeVis n i j (edges[i][j]!=0)
     )
     update n
     -- Edit Normals existed before 2018. Bake imported corner normals into mesh.
     local baseline=snapshotAsMesh n
     local needsEdit=false
     for i=1 to nf while not needsEdit do (
      local current=meshop.getFaceRNormals baseline i
      for j=1 to 3 do if (length (current[j]-normals[i][j]))>0.00001 do needsEdit=true
     )
     if mod k 50==0 do format "Imported % of %\\n" k count
     if needsEdit do (
     local en=Edit_Normals()
     addModifier n en
     select n
     max modify mode
     modPanel.setCurrentObject en
     local forceEval=snapshotAsMesh n
     local normalCount=en.GetNumNormals node:n
     if normalCount==0 do throw ("Cannot initialize normals: "+nm)
     en.Break selection:#{1..normalCount} node:n toAverage:false
     for i=1 to nf do (
      for j=1 to 3 do (
       local id=en.GetNormalID i j node:n
       local value=normals[i][j]
       en.SetNormal id &value node:n
       en.SetNormalExplicit id explicit:true node:n
      )
     )
     collapseStack n
     )
     n.material=undefined
     n.wirecolor=color 220 220 220
     setUserProp n "Category" cat
    )
   )
   fclose f
   f=undefined
   local categories=#()
   for n in built do appendIfUnique categories (getUserProp n "Category")
   for tag in categories do (
    local members=for n in built where (getUserProp n "Category")==tag collect n
    if members.count>0 do group members name:((substituteString tag " " "_")+"_Group")
   )
   max create mode
   select built
   viewport.setType #view_persp_user
   viewport.setTM (inverse (matrix3 [0.921083,-0.389367,0] [0.0914312,0.216289,0.972039] [-0.37848,-0.895328,0.23482] [-330,-2200,720]))
   max zoomext sel all
   clearSelection()
   format "Model imported: % parts, units mm. Save using File > Save As.\n" built.count
  ) catch (
   local errorText=getCurrentException()
   if f!=undefined do fclose f
   for n in built where isValidNode n do delete n
   format "Import error: %\n" errorText
   throw()
  )
 )
)




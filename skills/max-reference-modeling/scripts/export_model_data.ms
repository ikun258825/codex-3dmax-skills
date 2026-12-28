-- Load in source Max scene, then call exportLegacyModelData modelNodes outputPath.
-- Writes evaluated STATIC world-space meshes; does not change the source scene.
global exportLegacyModelData
fn exportLegacyModelData modelNodes outputPath = (
 if modelNodes.count<1 do throw "No geometry nodes supplied."
 for n in modelNodes do (
  if not isValidNode n or superClassOf n!=GeometryClass do throw "Export list must contain only geometry nodes."
 )
 local stream=undefined
 try (
  stream=fopen outputPath "wb"
  if stream==undefined do throw "Cannot create model data file. Create its parent directory first."
  writeLong stream 20181116
  writeLong stream modelNodes.count
  for n in modelNodes do (
   writeString stream n.name
   local category=getUserProp n "Category"
   if category==undefined do category="Model"
   writeString stream (category as string)
   local m=snapshotAsMesh n
   writeLong stream m.numverts
   writeLong stream m.numfaces
   for i=1 to m.numverts do (
    local v=getVert m i
    writeFloat stream v.x
    writeFloat stream v.y
    writeFloat stream v.z
   )
   for i=1 to m.numfaces do (
    local face=getFace m i
    writeLong stream (face.x as integer)
    writeLong stream (face.y as integer)
    writeLong stream (face.z as integer)
    writeLong stream (getFaceSmoothGroup m i)
    for j=1 to 3 do writeByte stream (if getEdgeVis m i j then 1 else 0)
    for normalValue in meshop.getFaceRNormals m i do (
     writeFloat stream normalValue.x
     writeFloat stream normalValue.y
     writeFloat stream normalValue.z
    )
   )
  )
  fclose stream
  stream=undefined
  modelNodes.count
 ) catch (
  if stream!=undefined do fclose stream
  throw()
 )
)


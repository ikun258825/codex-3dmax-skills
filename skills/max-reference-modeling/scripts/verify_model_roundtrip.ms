-- Run in an independent Max process; loads two scenes, never saves over them.
-- verifyModelRoundtrip sourcePath rebuiltPath reportPath
global verifyModelRoundtrip
fn verifyModelRoundtrip sourcePath rebuiltPath reportPath = (
 units.SystemType=#millimeters
 units.SystemScale=1
 loadMaxFile sourcePath quiet:true useFileUnits:true
 local sourceNodes=for n in geometry where n.renderable collect n
 local originals=for n in sourceNodes collect #(n.name,(snapshotAsMesh n))
 loadMaxFile rebuiltPath quiet:true useFileUnits:true
 if geometry.count!=originals.count do throw "Object count changed."
 local maxPositionError=0.0
 local maxNormalError=0.0
 local totalFaces=0
 for item in originals do (
  local found=for n in geometry where n.name==item[1] collect n
  if found.count!=1 do throw ("Object name mismatch: "+item[1])
  local n=found[1]
  local current=snapshotAsMesh n
  if current.numverts!=item[2].numverts or current.numfaces!=item[2].numfaces do throw ("Mesh counts mismatch: "+n.name)
  totalFaces+=current.numfaces
  for i=1 to current.numverts do maxPositionError=amax maxPositionError (length ((getVert current i)-(getVert item[2] i)))
  for i=1 to current.numfaces do (
   if (getFace current i)!=(getFace item[2] i) do throw ("Topology mismatch: "+n.name)
   if (getFaceSmoothGroup current i)!=(getFaceSmoothGroup item[2] i) do throw ("Smoothing group mismatch: "+n.name)
   for j=1 to 3 do if (getEdgeVis current i j)!=(getEdgeVis item[2] i j) do throw ("Edge visibility mismatch: "+n.name)
   local an=meshop.getFaceRNormals current i
   local bn=meshop.getFaceRNormals item[2] i
   for j=1 to 3 do maxNormalError=amax maxNormalError (length(an[j]-bn[j]))
  )
  if n.modifiers.count!=0 or n.material!=undefined or classof n!=Editable_mesh do throw ("Unexpected model dependency: "+n.name)
 )
 if maxPositionError>0.001 or maxNormalError>0.0001 do throw "Geometry/normal roundtrip tolerance exceeded."
 if cameras.count>0 or lights.count>0 do throw "Unexpected camera or light in model-only rebuild."
 local f=createFile reportPath
 format "Verification environment: Max %\nObjects=% Triangles=%\nMax_vertex_error_mm=%\nMax_corner_normal_error=%\nTopology, smoothing groups and edge visibility identical.\nNo assigned materials or modifiers. No cameras or lights.\nOnly actual execution in target Max version proves target-version compatibility.\n" (maxVersion()) geometry.count totalFaces maxPositionError maxNormalError to:f
 close f
 true
)


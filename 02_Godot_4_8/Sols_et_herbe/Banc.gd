extends Node3D
# Un seul maillage, réutilisé sur le plan de contrôle.
func _ready():
 var mm=MultiMesh.new()
 mm.transform_format=MultiMesh.TRANSFORM_3D
 mm.mesh=preload("res://GF_Grass_01/GF_Grass_01.res")
 var rng=RandomNumberGenerator.new()
 rng.seed=170111
 var poses:Array[Transform3D]=[Transform3D.IDENTITY]
 for i in 2450:
  var x=rng.randf_range(-5.95,5.95)
  var z=rng.randf_range(-5.95,5.95)
  var forme=.42+.22*sin(3.*x+1.7*z)+.16*sin(z*3.7-2.*x)+.14*cos(5.32*x+7.*z)
  if rng.randf()>forme or Vector2(x,z).length()<.36 or (abs(x)<.47 and z>0. and z<1.15):continue
  var a=rng.randf_range(0.,TAU)
  var s=rng.randf_range(.49,1.02)
  poses.append(Transform3D(Basis(Vector3.UP,a).scaled(Vector3(s,s*rng.randf_range(.88,1.08),s)),Vector3(x,0,z)))
 mm.instance_count=poses.size()
 for i in poses.size():mm.set_instance_transform(i,poses[i])
 $Brins.multimesh=mm

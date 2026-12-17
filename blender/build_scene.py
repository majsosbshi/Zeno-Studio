"""Build an editable Blender scene from Zeno scene.json.
Unresolved generated assets are represented by clearly named proxy meshes.
Run: blender -b --python blender/build_scene.py -- --scene scene.json --output renders/preview --quality preview
Final renders require --approved-preview.
"""
import argparse, json, math
from pathlib import Path
import bpy
from mathutils import Vector

def parse_args():
    import sys
    argv=sys.argv[sys.argv.index("--")+1:] if "--" in sys.argv else []
    p=argparse.ArgumentParser()
    p.add_argument("--scene",required=True)
    p.add_argument("--output",required=True)
    p.add_argument("--quality",choices=["preview","draft","final"],default="preview")
    p.add_argument("--approved-preview",action="store_true")
    return p.parse_args(argv)

def material(name, color, metallic=0.0, roughness=.55):
    m=bpy.data.materials.new(name); m.diffuse_color=(*color,1); m.use_nodes=True
    bs=m.node_tree.nodes.get("Principled BSDF")
    bs.inputs["Base Color"].default_value=(*color,1)
    bs.inputs["Metallic"].default_value=metallic; bs.inputs["Roughness"].default_value=roughness
    return m

def look_at(obj, point):
    obj.rotation_euler=(Vector(point)-obj.location).to_track_quat("-Z","Y").to_euler()

def main():
    args=parse_args()
    if args.quality=="final" and not args.approved_preview:
        raise SystemExit("Final render blocked: render and review a moving preview first, then pass --approved-preview.")
    source=Path(args.scene).resolve()
    out=Path(args.output).resolve(); out.mkdir(parents=True,exist_ok=True)
    data=json.loads(source.read_text(encoding="utf-8"))
    shots=data.get("shots") or []
    if not shots: raise SystemExit("scene.json has no shots.")
    fps=int(data.get("fps",24)); duration=float(data.get("duration_seconds",8))
    total_frames=max(1,round(duration*fps))
    render_seconds=min(duration,10.0) if args.quality=="preview" else duration
    end_frame=max(1,round(render_seconds*fps))
    width,height={"preview":(540,960),"draft":(720,1280),"final":(1080,1920)}[args.quality]
    bpy.ops.object.select_all(action="SELECT"); bpy.ops.object.delete(use_global=False)
    scene=bpy.context.scene; scene.render.engine="BLENDER_EEVEE"
    scene.render.resolution_x=width; scene.render.resolution_y=height; scene.render.resolution_percentage=100
    scene.render.fps=fps; scene.frame_start=1; scene.frame_end=end_frame
    scene.render.image_settings.file_format="PNG"; scene.render.filepath=str(out/"frames"/"frame_")
    (out/"frames").mkdir(exist_ok=True)
    scene.render.film_transparent=False
    scene.view_settings.view_transform="Standard"
    world=bpy.data.worlds.new("Zeno World") if not bpy.data.worlds else bpy.data.worlds[0]
    scene.world=world; world.use_nodes=True; world.node_tree.nodes["Background"].inputs[0].default_value=(.035,.055,.09,1)
    world.node_tree.nodes["Background"].inputs[1].default_value=.45
    ground_mat=material("Ground | matte",(.075,.09,.12),0,.9)
    bpy.ops.mesh.primitive_plane_add(size=200, location=(0,0,-.08)); ground=bpy.context.object; ground.name="Environment Ground"; ground.data.materials.append(ground_mat)
    # Cinematic key and fill lighting.
    ld=bpy.data.lights.new("Warm Key","AREA"); ld.energy=1800; ld.shape="DISK"; ld.size=9
    key=bpy.data.objects.new("Warm Key",ld); scene.collection.objects.link(key); key.location=(4,-6,9); look_at(key,(0,0,0))
    fd=bpy.data.lights.new("Cool Fill","AREA"); fd.energy=850; fd.size=10
    fill=bpy.data.objects.new("Cool Fill",fd); scene.collection.objects.link(fill); fill.location=(-7,-1,5); look_at(fill,(0,0,1))
    cd=bpy.data.cameras.new("Zeno Cinematic Camera"); cam=bpy.data.objects.new("Zeno Cinematic Camera",cd); scene.collection.objects.link(cam); scene.camera=cam
    cd.lens=50
    # Distribute shot assets along the same continuous camera path.
    shot_start=0.0
    for si,shot in enumerate(shots):
        shot_duration=float(shot.get("duration_seconds",duration/len(shots)))
        center=Vector((si*3.5,0,0))
        assets=shot.get("assets") or []
        if not assets:
            assets=[{"id":"proxy-"+str(si+1),"kind":"proxy","prompt":"No generated asset URI supplied; placeholder only."}]
        for ai,asset in enumerate(assets):
            uri=asset.get("asset_uri")
            if uri and Path(uri).exists() and uri.lower().endswith(".glb"):
                before=set(bpy.data.objects)
                bpy.ops.import_scene.gltf(filepath=str(Path(uri).resolve()))
                imported=[o for o in set(bpy.data.objects)-before if o.type in {"MESH","EMPTY","ARMATURE"}]
                root=next((o for o in imported if o.parent is None),None)
                if root: root.location=center+Vector((ai*1.3,0,0))
            else:
                bpy.ops.mesh.primitive_uv_sphere_add(segments=32, ring_count=20, radius=.8, location=center+Vector((ai*1.6,0,.8)))
                obj=bpy.context.object; obj.name="PROXY — "+str(asset.get("id","asset"))+" — replace with generated GLB"
                obj["asset_prompt"]=str(asset.get("prompt",""))
                obj["asset_status"]="proxy_not_generated"
                obj.data.materials.append(material("Proxy blue",(.12,.34,.48),.35,.32))
                obj.keyframe_insert(data_path="location",frame=max(1,round(shot_start*fps)+1))
                obj.location.z+=float((shot.get("motion") or {}).get("intensity",.2))*.45
                obj.keyframe_insert(data_path="location",frame=max(1,round((shot_start+shot_duration)*fps)))
        camera=shot.get("camera") or {}
        start=camera.get("start",[4,-7,3]); end=camera.get("end",[2,-7,2.5])
        start_vec=Vector(start)+Vector((si*3.5,0,0)); end_vec=Vector(end)+Vector((si*3.5,0,0))
        cam.location=start_vec; look_at(cam,center+Vector((0,0,.8))); cam.keyframe_insert(data_path="location",frame=max(1,round(shot_start*fps)+1)); cam.keyframe_insert(data_path="rotation_euler",frame=max(1,round(shot_start*fps)+1))
        cam.location=end_vec; look_at(cam,center+Vector((0,0,.8))); cam.keyframe_insert(data_path="location",frame=max(1,round((shot_start+shot_duration)*fps))); cam.keyframe_insert(data_path="rotation_euler",frame=max(1,round((shot_start+shot_duration)*fps)))
        shot_start+=shot_duration
    # Smooth interpolation between keyframes.
    for obj in bpy.data.objects:
        if obj.animation_data and obj.animation_data.action:
            for fc in obj.animation_data.action.fcurves:
                for kp in fc.keyframe_points: kp.interpolation="BEZIER"
    scene.frame_set(1)
    bpy.ops.wm.save_as_mainfile(filepath=str(out/"scene.blend"))
    bpy.ops.render.render(animation=True)
    print("ZENO_RENDER_COMPLETE",json.dumps({"blend":str(out/"scene.blend"),"frames":str(out/"frames"),"fps":fps,"rendered_seconds":render_seconds,"resolution":[width,height],"proxy_assets":True}))
if __name__=="__main__": main()

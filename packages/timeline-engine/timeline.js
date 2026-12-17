/* Zeno timeline helpers. Browser-safe, dependency-free. */
export const TRACK_TYPES = ["video","scene3d","camera","motion","text","audio","fx","transition"];
export function createTimeline(durationSeconds=8,fps=24){
  const types=[["scene3d","مشاهد 3D"],["camera","الكاميرا"],["motion","الحركة"],["video","الفيديو"],["text","النصوص"],["audio","الصوت"],["fx","المؤثرات"]];
  return {schema_version:"1.0.0",fps,duration_seconds:durationSeconds,tracks:types.map(([type,name],i)=>({id:"track-"+(i+1),type,name,enabled:true,muted:false,clips:[]}))};
}
export function addClip(timeline,trackId,clip){
  const track=timeline.tracks.find(t=>t.id===trackId);
  if(!track) throw new Error("Timeline track not found: "+trackId);
  if(!Number.isFinite(clip.start)||clip.start<0||!Number.isFinite(clip.duration)||clip.duration<=0) throw new Error("Clip start/duration is invalid");
  if(clip.start+clip.duration>timeline.duration_seconds+1e-6) throw new Error("Clip exceeds timeline duration");
  track.clips.push({...clip,id:clip.id||crypto.randomUUID()});
  track.clips.sort((a,b)=>a.start-b.start);
  return track.clips.at(-1);
}
export function validateTimeline(t){
  const errors=[];
  if(t?.schema_version!=="1.0.0") errors.push("Unsupported timeline schema version");
  if(!Number.isFinite(t?.fps)||t.fps<=0) errors.push("fps must be positive");
  if(!Number.isFinite(t?.duration_seconds)||t.duration_seconds<=0) errors.push("duration_seconds must be positive");
  if(!Array.isArray(t?.tracks)) errors.push("tracks must be an array");
  for(const track of t?.tracks||[]){
    if(!TRACK_TYPES.includes(track.type)) errors.push("Unknown track type: "+track.type);
    for(const clip of track.clips||[]) if(clip.start<0||clip.duration<=0||clip.start+clip.duration>t.duration_seconds+1e-6) errors.push("Invalid clip range in "+track.id);
  }
  return {valid:errors.length===0,errors};
}

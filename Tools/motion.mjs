// Compare a measured channel in physical units. Preserve timestamps, including
// dropped frames. The candidate must cover the whole reference interval.
import fs from 'node:fs'
import path from 'node:path'
import {fileURLToPath} from 'node:url'

function validate(frames){
  if (!Array.isArray(frames)||frames.length<2) throw Error('Supply at least two frames')
  frames.forEach(({ms,value},i)=>{
    if(!Number.isFinite(value)||!Number.isFinite(ms)||ms<0||(i && ms<=frames[i-1].ms))
      throw Error('Expected finite observations at increasing millisecond timestamps')
  })
}
function interpolate(frames,ms){
  let lo=0,hi=frames.length-1
  if(ms<=frames[0].ms)return frames[0].value
  if(ms>=frames[hi].ms)return frames[hi].value
  while(hi-lo>1){
    const mid=(lo+hi)>>1
    if(ms>=frames[mid].ms)lo=mid
    else hi=mid
  }
  const a=frames[lo],b=frames[hi]
  return a.value+(b.value-a.value)*(ms-a.ms)/(b.ms-a.ms)
}
function settle(frames,epsilon){
  const end=frames.at(-1).value
  for(let i=frames.length-2;i>=0;i--)if(Math.abs(frames[i].value-end)>epsilon)return frames[i+1].ms
  return frames[0].ms
}
export function compareMotion(reference,candidate){
  const a=reference.frames,b=candidate.frames
  validate(a)
  validate(b)
  const {tolerance=.06,timingMs=34,settleTolerance=.01,maxGapMs=50}=reference
  for(const x of [tolerance,timingMs,settleTolerance,maxGapMs])
    if(!Number.isFinite(x)||x<0)throw Error('Tolerances must be nonnegative and finite')
  const times=[...new Set([...a,...b].map(f=>f.ms))].sort((x,y)=>x-y)
  const frames=times.map(ms=>{
    const expected=interpolate(a,ms),actual=interpolate(b,ms)
    return {ms,expected,actual,error:Math.abs(expected-actual)}
  })
  const worst=frames.reduce((r,v)=>v.error>r.error?v:r)
  const settledMs=[settle(a,settleTolerance),settle(b,settleTolerance)]
  const deltaMs=settledMs[1]-settledMs[0]
  const maxGap=Math.max(...b.slice(1).map((f,i)=>f.ms-b[i].ms))
  const covered=b[0].ms<=a[0].ms+timingMs && b.at(-1).ms>=a.at(-1).ms-timingMs
  return {pass:covered && worst.error<=tolerance && Math.abs(deltaMs)<=timingMs && maxGap<=maxGapMs,
    covered,maxGap,settledMs,deltaMs,worst,frames}
}
if(process.argv[1] && path.resolve(process.argv[1])===fileURLToPath(import.meta.url)){
  const [ref,actual,out]=process.argv.slice(2)
  if(!ref||!actual)throw Error('Usage: node motion.mjs reference.json actual.json [report.json]')
  const load=file=>JSON.parse(fs.readFileSync(file,'utf8'))
  const result=compareMotion(load(ref),load(actual))
  if(out)fs.writeFileSync(out,JSON.stringify(result,null,2)+'\n')
  console.log(JSON.stringify({...result,frames:result.frames.length}))
  if(!result.pass)process.exitCode=1
}

// Measure isolated single-line text on a flat background. Supply equal crops
// and the same content at native resolution. The border must be empty.
import fs from 'node:fs'
import path from 'node:path'
import {fileURLToPath} from 'node:url'
import {readPNG} from './compare.mjs'

export function ink(image,threshold=36){
  const {width:w,height:h,data}=image
  if(!Number.isFinite(threshold)||threshold<=0||threshold>255)throw Error('Invalid contrast threshold')
  const columns=new Array(w).fill(0),rows=new Array(h).fill(0)
  let left=w,right=-1,top=h,bottom=-1,pixels=0
  for(let y=0;y<h;y++)for(let x=0;x<w;x++){
    const i=4*(y*w+x)
    const contrast=Math.max(...[0,1,2,3].map(c=>Math.abs(data[i+c]-data[c])))
    if(contrast<threshold)continue
    columns[x]++
    rows[y]++
    pixels++
    left=Math.min(x,left)
    right=Math.max(x,right)
    top=Math.min(y,top)
    bottom=Math.max(y,bottom)
  }
  if(!pixels)throw Error('No text detected. Check the crop and threshold')
  const gaps=[]
  for(let x=left;x<=right;x++)if(!columns[x]){
    const start=x
    while(!columns[x] && x<=right)x++
    gaps.push(x-start)
  }
  return {left,top,right,bottom,width:right-left+1,height:bottom-top+1,pixels,
    occupancy:pixels/((right-left+1)*(bottom-top+1)),gaps,
    clipped:left===0||top===0||right===w-1||bottom===h-1}
}
export function compareInk(a,b,threshold){
  if(a.width!==b.width || a.height!==b.height)throw Error('Use identical crop dimensions')
  const ref=ink(a,threshold),actual=ink(b,threshold)
  const offsets=['left','top','right','bottom'].map(k=>actual[k]-ref[k])
  const densityDelta=actual.occupancy-ref.occupancy
  return {ref,actual,offsets,densityDelta,pass:!ref.clipped && !actual.clipped &&
    offsets.every(d=>Math.abs(d)<=1) && Math.abs(densityDelta)<=.06}
}
if(process.argv[1] && path.resolve(process.argv[1])===fileURLToPath(import.meta.url)){
  const [ref,actual,threshold]=process.argv.slice(2)
  const read=file=>readPNG(fs.readFileSync(file))
  const result=compareInk(read(ref),read(actual),threshold===undefined?undefined:Number(threshold))
  console.log(JSON.stringify(result,null,2))
  if(!result.pass)process.exitCode=1
}

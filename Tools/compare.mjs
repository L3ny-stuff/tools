// No external dependencies. Input is a pair of lossless, 8-bit RGB/RGBA PNG captures.
import fs from 'node:fs'
import path from 'node:path'
import {fileURLToPath} from 'node:url'
import zlib, {inflateSync,deflateSync} from 'node:zlib'
// Node 18 and 20 have no native zlib.crc32. Keep the same tool usable with the build runtime.
const crc32=zlib.crc32 ?? (() => {
  const table=Uint32Array.from({length:256},(_,n)=>{
    for(let bit=0;bit<8;bit++) n=(n>>>1)^((n&1)?0xedb88320:0)
    return n
  })
  return bytes=>{
    let crc=0xffffffff
    for(const byte of bytes) crc=table[(crc^byte)&255]^(crc>>>8)
    return (crc^0xffffffff)>>>0
  }
})()
const signature=Buffer.from('89504e470d0a1a0a','hex')
function assert(ok,reason){if(!ok)throw Error(reason)}
function chunk(name,bytes){
  const raw=Buffer.concat([Buffer.from(name),bytes]), n=Buffer.alloc(4), crc=Buffer.alloc(4)
  n.writeUInt32BE(bytes.length);crc.writeUInt32BE(crc32(raw))
  return Buffer.concat([n,raw,crc])
}
export function png(width,height,data){
  const head=Buffer.alloc(13);head.writeUInt32BE(width);head.writeUInt32BE(height,4);head[8]=8;head[9]=6
  const stride=4*width, raw=Buffer.alloc((stride+1)*height)
  for(let y=0;y<height;y++) raw.set(data.subarray(y*stride,(y+1)*stride),y*(stride+1)+1)
  return Buffer.concat([signature,chunk('IHDR',head),chunk('IDAT',deflateSync(raw)),chunk('IEND',Buffer.alloc(0))])
}
function paeth(a,b,c){
  const da=Math.abs(b-c),db=Math.abs(a-c),dc=Math.abs(a+b-2*c)
  return da<=db&&da<=dc?a:db<=dc?b:c
}
export function readPNG(buffer){
  assert(buffer.subarray(0,8).equals(signature),'Export both captures as PNG')
  let width,height,bpp,ended=false;const blocks=[]
  for(let i=8;i+12<=buffer.length;){
    const n=buffer.readUInt32BE(i),end=i+8+n
    assert(end+4<=buffer.length && crc32(buffer.subarray(i+4,end))===buffer.readUInt32BE(end),'Invalid PNG checksum')
    const name=buffer.toString('ascii',i+4,i+8),data=buffer.subarray(i+8,end)
    if(name==='IHDR'){
      width=data.readUInt32BE(0);height=data.readUInt32BE(4);bpp=data[9]===6?4:3
      assert(width>0 && height>0 && width*height<=24000000 && data[8]===8 && [2,6].includes(data[9]) && !data[10]&&!data[11]&&!data[12],'Use non-interlaced 8-bit RGB or RGBA PNG up to 24 MP')
    }else if(name==='IDAT')blocks.push(data)
    else if(name==='IEND'){ended=true;break}
    i=end+4
  }
  assert(ended && bpp && blocks.length,'Incomplete PNG')
  const stride=width*bpp, length=(stride+1)*height
  const raw=inflateSync(Buffer.concat(blocks),{maxOutputLength:length})
  assert(raw.length===length,'Unexpected PNG size')
  const data=Buffer.alloc(width*height*4,255)
  let p=0
  for(let y=0;y<height;y++){
    const f=raw[p++];assert(f<=4,'Unsupported row filter')
    for(let x=0;x<stride;x++,p++){
      const a=x>=bpp?raw[p-bpp]:0,b=y?raw[p-stride-1]:0,c=x>=bpp&&y?raw[p-stride-1-bpp]:0
      raw[p]+=f===0?0:f===1?a:f===2?b:f===3?(a+b)>>1:paeth(a,b,c)
      data[(width*y+Math.floor(x/bpp))*4+x%bpp]=raw[p]
    }
  }
  return {width,height,data}
}
function rect(r,w,h){
  assert(Array.isArray(r)&&r.length===4&&r.every(Number.isInteger)&&r[0]>=0&&r[1]>=0&&r[2]>0&&r[3]>0&&r[0]+r[2]<=w&&r[1]+r[3]<=h,'Invalid or out-of-bounds rectangle '+JSON.stringify(r))
  return r
}
function inside(x,y,[a,b,w,h]){return x>=a&&y>=b&&x<a+w&&y<b+h}
function stats(name,box,opts){
  const {tolerance=10,maxChanged=0.02}=opts
  assert(Number.isFinite(tolerance)&&tolerance>=0&&tolerance<=255&&Number.isFinite(maxChanged)&&maxChanged>=0&&maxChanged<=1,'Invalid comparison thresholds')
  return {name,box,tolerance,maxChanged,pixels:0,changed:0,sum:0,bounds:null}
}
export function compare(ref,actual,spec={}){
  const crop=(im,r)=>rect(r??[0,0,im.width,im.height],im.width,im.height)
  const [rx,ry,w,h]=crop(ref,spec.reference),[ax,ay,aw,ah]=crop(actual,spec.actual)
  const scaled=w!==aw||h!==ah
  assert(!scaled||spec.resize===true,'Menu sizes differ. Match the capture dimensions or explicitly enable resize to inspect normalized pixels.')
  const masks=(spec.ignore??[]).map(r=>rect(r,w,h))
  const regions=[stats('Full crop',[0,0,w,h],spec),...(spec.regions??[]).map(r=>stats(r.name,rect(r.box,w,h),{...spec,...r}))]
  const data=Buffer.alloc(w*h*4)
  for(let y=0;y<h;y++) for(let x=0;x<w;x++){
    const p=4*(y*w+x)
    if(masks.some(r=>inside(x,y,r)))continue
    const a=((ry+y)*ref.width+rx+x)*4,b=((ay+Math.floor((y+.5)*ah/h))*actual.width+ax+Math.floor((x+.5)*aw/w))*4
    let error=0
    for(let k=0;k<4;k++) error=Math.max(error,Math.abs(ref.data[a+k]-actual.data[b+k]))
    let bad=false
    for(const r of regions){
      if(!inside(x,y,r.box))continue
      r.pixels++;r.sum+=error
      if(error<=r.tolerance)continue
      r.changed++;bad=true
      const [l,t,right,bottom]=r.bounds??[x,y,x,y]
      r.bounds=[Math.min(x,l),Math.min(y,t),Math.max(x,right),Math.max(y,bottom)]
    }
    const gray=Math.round((ref.data[a]+ref.data[a+1]+ref.data[a+2])/8)
    data[p]=bad?255:gray;data[p+1]=bad?36:gray;data[p+2]=bad?110:gray;data[p+3]=255
  }
  for(const r of regions){
    assert(r.pixels>0,'Empty comparison region '+r.name)
    r.changedFraction=r.changed/r.pixels;r.meanMaxChannelError=r.sum/r.pixels;delete r.sum
    r.pass=r.changedFraction<=r.maxChanged
  }
  const report={pass:regions.every(r=>r.pass),reference:[rx,ry,w,h],actual:[ax,ay,aw,ah],resized:scaled,ignored:w*h-regions[0].pixels,regions}
  return {report,diff:png(w,h,data)}
}
if(process.argv[1] && path.resolve(process.argv[1])===fileURLToPath(import.meta.url)){
  const [a,b,specFile,out='comparison']=process.argv.slice(2)
  assert(a&&b,'node compare.mjs reference.png studio.png [spec.json] [outputFolder]')
  const read=f=>readPNG(fs.readFileSync(f))
  const {report,diff}=compare(read(a),read(b),specFile?JSON.parse(fs.readFileSync(specFile,'utf8')):{})
  fs.mkdirSync(out,{recursive:true})
  fs.writeFileSync(path.join(out,'diff.png'),diff)
  fs.writeFileSync(path.join(out,'report.json'),JSON.stringify(report,null,2)+'\n')
  for(const s of report.regions)console.log(s.pass?'PASS':'FAIL',s.name,s.changed+'/'+s.pixels,'changed',s.bounds??'')
  if(!report.pass) process.exitCode=1
}

// Small deterministic ZIP writer for the project files selected by the builder.
import fs from 'node:fs'
import {deflateRawSync,inflateRawSync} from 'node:zlib'
import {strict as assert} from 'node:assert'
const table=Uint32Array.from({length:256},(_,n)=>{
  for(let i=0;i<8;i++) n=(n>>>1)^((n&1)?0xedb88320:0)
  return n
})
function crc(data){
  let result=0xffffffff
  for(const n of data) result=(result>>>8)^table[(result^n)&255]
  return (result^0xffffffff)>>>0
}
export function bundle(name,files){
  const data=[], directory=[]
  let offset=0
  for(const file of files){
    const path=Buffer.from(name+'/'+file)
    const raw=fs.readFileSync(file), compressed=deflateRawSync(raw)
    const header=Buffer.alloc(30)
    header.writeUInt32LE(0x04034b50)
    header.writeUInt16LE(20,4)
    header.writeUInt16LE(0x800,6)
    header.writeUInt16LE(8,8)
    header.writeUInt16LE(33,12)
    header.writeUInt32LE(crc(raw),14)
    header.writeUInt32LE(compressed.length,18)
    header.writeUInt32LE(raw.length,22)
    header.writeUInt16LE(path.length,26)
    const index=Buffer.alloc(46)
    index.writeUInt32LE(0x02014b50)
    index.writeUInt16LE(20,4)
    header.copy(index,6,4,30)
    index.writeUInt32LE(offset,42)
    data.push(header,path,compressed)
    directory.push(index,path)
    offset+=header.length+path.length+compressed.length
  }
  const end=Buffer.alloc(22),central=Buffer.concat(directory)
  end.writeUInt32LE(0x06054b50)
  end.writeUInt16LE(files.length,8)
  end.writeUInt16LE(files.length,10)
  end.writeUInt32LE(central.length,12)
  end.writeUInt32LE(offset,16)
  const archive=Buffer.concat([...data,central,end])
  // Read back each indexed entry, including compressed content and CRC, before writing the archive.
  for(const file of files){
    const local=archive.readUInt32LE(offset+42)
    const length=archive.readUInt16LE(offset+28)
    const start=local+30+length
    assert.equal(archive.toString('utf8',offset+46,offset+46+length),name+'/'+file)
    const bytes=inflateRawSync(archive.subarray(start,start+archive.readUInt32LE(offset+20)))
    assert.equal(crc(bytes),archive.readUInt32LE(offset+16))
    assert(bytes.equals(fs.readFileSync(file)),file+' changed during packaging')
    offset+=46+length
  }
  const target=name+'-Source.zip'
  fs.writeFileSync(target,archive)
  assert(archive.equals(fs.readFileSync(target)))
  console.log('Packaged',files.length,'files in',target)
}


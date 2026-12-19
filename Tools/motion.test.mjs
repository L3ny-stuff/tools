import assert from 'node:assert/strict'
import {compareMotion} from './motion.mjs'
import {compareInk,ink} from './typography.mjs'
const series=(...frames)=>({frames:frames.map(([ms,value])=>({ms,value}))})
const base=series([0,0],[20,.5],[40,1],[80,1])
assert(compareMotion(base,series([0,0],[10,.25],[40,1],[80,1])).pass)
assert(!compareMotion(base,series([0,0],[20,.5],[30,1.2],[40,1],[80,1])).pass)
assert(!compareMotion(base,series([0,0],[40,1])).pass)
assert(!compareMotion(base,series([0,0],[40,1],[110,1])).pass)
assert(!compareMotion({...base,tolerance:1},series([0,0],[40,.5],[80,1])).pass)
assert.throws(()=>compareMotion(base,series([0,0],[0,1])))
assert.throws(()=>compareMotion(base,series([0,NaN],[10,1])))
assert.throws(()=>compareMotion({...base,timingMs:-1},base))
const image=(x,extra=0)=>{
  const data=Buffer.alloc(80*4)
  for(let row=1;row<=5;row++)for(const i of [x,x+3,x+3+extra])data[(row*10+i)*4]=180
  return {width:10,height:8,data}
}
assert(compareInk(image(2),image(3)).pass)
assert.deepEqual(ink(image(2)).gaps,[2])
assert(!compareInk(image(2),image(4)).pass)
assert(!compareInk(image(2),image(2,1)).pass)
assert(ink(image(0)).clipped)
assert.throws(()=>ink({width:1,height:1,data:Buffer.alloc(4)}))
assert.throws(()=>compareInk(image(2),{...image(2),height:5}))
console.log('Passed 8 motion and 7 typography checks')

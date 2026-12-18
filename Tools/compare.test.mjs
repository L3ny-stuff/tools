import {compare,png,readPNG} from './compare.mjs'
import assert from 'node:assert/strict'
const a=readPNG(png(20,12,Buffer.alloc(960,255))), b=structuredClone(a)
assert(compare(a,b).report.pass)
b.data[4*(3*20+6)]=150
const {diff,report}=compare(a,b,{regions:[{name:'Indicator',box:[5,2,2,2],maxChanged:0}]})
assert.equal(report.pass,false)
assert.equal(report.regions[0].pass,true)
assert.deepEqual(report.regions[1].bounds,[6,3,6,3])
assert.equal(readPNG(diff).data[4*(3*20+6)+1],36)
assert(compare(a,b,{maxChanged:0,ignore:[[6,3,1,1]]}).report.pass)
assert(compare(a,b,{maxChanged:0,tolerance:105}).report.pass)
assert.throws(()=>compare(a,b,{reference:[0,0,10,6]}))
assert(compare(a,b,{reference:[0,0,10,6],resize:true}).report.resized)
assert.throws(()=>compare(a,b,{ignore:[[0,0,20,12]]}))
assert.throws(()=>compare(a,b,{actual:[-1,0,3,3]}))
const corrupt=png(20,12,a.data);corrupt[18]^=1
assert.throws(()=>readPNG(corrupt))
console.log('12 visual comparison checks passed')

const assert=require('node:assert/strict'),data=require('./data.js'),{offer}=require('./valuation.js');
assert.equal(offer(data,'ZiPS-P',8,'ev',10),327.556);
assert.equal(offer(data,'ZiPS-P',8,'75',10),205.629083);
assert.equal(offer(data,'R3b',9,'ev',10),174.042);
assert.equal(offer(data,'Full ZiPS',9,'75',10),null);
assert.ok(Math.abs(offer(data,'ZiPS-P',8,'ev',20)-655.112)<1e-8);
for(const m of ['R3b','R2','ZiPS-P'])for(const y of [8,9]){const a=['25','50','75','90'].map(c=>offer(data,m,y,c,10));assert.ok(a.every((v,i)=>i===0||v<a[i-1]));}
assert.throws(()=>offer(data,'R3b',8,'ev',0));console.log('All valuation checks passed.');

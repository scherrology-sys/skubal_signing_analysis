// Linear scaling is exact for a fixed salary structure and fixed growth/discount,
// zero incremental tax and zero extra costs. Risk thresholds use saved quantiles.
function offer(data,model,years,criterion,price){
 const m=data.models[model];
 if(!m||![8,9].includes(years)||!Number.isFinite(price)||price<=0) throw Error('Invalid input');
 const i=['25','50','75','90'].indexOf(criterion);
 if(criterion!=='ev'&&i<0) throw Error('Unknown criterion');
 const base=criterion==='ev'?m['ev'+years]:m['risk'+years]?.[i];
 return base===undefined?null:base*(price/data.baseline.price);
}
if(typeof module!=='undefined') module.exports={offer};

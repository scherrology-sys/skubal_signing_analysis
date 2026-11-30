// Published checkpoint summaries, USD millions; not raw career draws.
const DATA = {
 annual:{R3b:[3.01,2.70,2.38,2.06,1.73,1.40,1.07,.77,.50],ZiPS:[5.2,4.8,4.3,3.7,3.2,2.9,2.5,2.2,1.7]},
 models:{R3b:{war:15.6144,pv:141.110169,ev8:169.594,ev9:174.042,risk8:[241.347002,157.238112,83.275850,32.170157],risk9:[247.451273,159.579023,83.887496,32.159709]},R2:{war:16.1971,pv:146.881,ev8:176.807,ev9:181.160,risk8:[252.704052,169.533467,90.735328,33.852430],risk9:[259.004166,172.272823,91.600318,34.034032]},'ZiPS-P':{war:30.7745,pv:276.509902,ev8:327.556,ev9:341.041,risk8:[444.077979,324.993003,205.629083,106.410151],risk9:[463.636030,335.610657,210.038427,107.423416]},'Full ZiPS':{war:30.5,pv:273.754,ev8:321.663,ev9:337.641}},
 ranges:[{name:'Historical (R3b)',low:23.0917,high:28.8196},{name:'Full ZiPS',low:11.7619,high:14.7541}],
 baseline:{price:10,growth:.03,discount:.05,benchmark:450,bonus:.1},
};
if(typeof module!=='undefined') module.exports=DATA;

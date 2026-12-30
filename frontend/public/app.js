var DB_ID=[1,4,2,5,6,3];

var FRONT=["/img/22c494774b.jpg", "/img/70cadf0152.jpg", "/img/87eba04008.jpg", "/img/cb691a02e4.jpg", "/img/da9e1a9cf4.jpg", "/img/60f0ba4d1b.jpg"];
var BOX=["/img/2104152060.jpg", "/img/d0a1179574.jpg", "/img/7b6ae74798.jpg", "/img/44a033d185.jpg", "/img/dc61b41a53.jpg", "/img/354aba2b74.jpg"];
var SKIN="/img/6f159d7c29.jpg";
var HAIR="/img/4878dc5eb0.jpg";
(window.S3IMG||[]).forEach(function(u,i){if(u)FRONT[i]=u});
var P=[
 {n:"VeuSoft",d:"Intense Moisturizing Cream",c:"Body Care",s:"100 gm",p:439,k:"#1B3A8C",k2:"#2C4FC0",sh:"tube"},
 {n:"VitBRIGHT",d:"De-Tanning Body Lotion",c:"Body Care",s:"150 ml",p:799,k:"#5B2A86",k2:"#F2EEF8",sh:"tube"},
 {n:"VeuSoft",d:"Daily Moisturizing Body Lotion",c:"Body Care",s:"300 ml",p:750,k:"#1B3A8C",k2:"#EEF1FA",sh:"pump"},
 {n:"TresSoft",d:"Hair Softener Serum",c:"Hair Care",s:"50 ml",p:535,k:"#B3202A",k2:"#CFD3DC",sh:"pump"},
 {n:"A9GEN",d:"Hair Nutrition Tablets",c:"Hair Care",s:"30 tablets",p:699,k:"#1E5E3A",k2:"#F4F4F1",sh:"jar"},
 {n:"VitGLEAM",d:"Face Wash Gel",c:"Face Care",s:"100 gm",p:390,k:"#5A3B26",k2:"#E8D9C8",sh:"tube"}
];
var PD=[
 {desc:"An intense moisturizing cream with a triple hydration formula of Aquaxyl, Filaggrin and Ceramide, made for normal to excessively dry skin.",for:"Normal to excessively dry skin",hl:["Triple hydration formula","24-hour hydration","For external use"],ing:["Aquaxyl","Filaggrin","Ceramide"],free:[],use:"body"},
 {desc:"A de-tanning body lotion with SPF 30, made for even tone and skin brightening, with kojic acid dipalmitate, N-butylresorcinol, niacinamide, alpha arbutin and betain.",for:"All skin types",hl:["SPF 30","Brighten, protect, nourish","For even tone"],ing:["Kojic Acid Dipalmitate","N-Butylresorcinol","Niacinamide","Alpha Arbutin","Betain"],free:[],use:"body"},
 {desc:"A light daily moisturizing lotion for normal, dry and sensitive skin, with intense moisturization, deep hydration and barrier reformation.",for:"Normal, dry and sensitive skin",hl:["Intense moisturization","Deep hydration","Barrier reformation","Lightweight, non-comedogenic"],ing:["Ceramide Complex","Oat Lipids","Aquaxyl","Hyaluronic Acid","Shea Butter","Vitamin E"],free:["Mineral oil free","Paraben free"],use:"body"},
 {desc:"A hair softener serum for dry, frizzy, damaged, coloured and heat-damaged hair. It softens and nourishes, with UV and heat protection.",for:"Dry, frizzy, damaged, coloured and heat-damaged hair",hl:["Softening","Nourishing","UV and heat protection"],ing:["Argan Oil","Jojoba Oil"],free:["Paraben free","Mineral oil free"],use:"hair"},
 {desc:"A nutraceutical hair growth support formula that nourishes hair from within and supports healthy hair growth.",for:"Hair growth support",hl:["Nourishes hair from within","Supports healthy hair growth","Strengthens hair"],ing:[],free:[],use:"tablet"},
 {desc:"A skin-friendly, pH 5.5 face wash gel. An intense brightening and exfoliating face cleanser with kojic acid, lactic acid, glutathione and vitamin E.",for:"All skin types",hl:["Exfoliate","Brighten","Rejuvenate"],ing:["Kojic Acid","Lactic Acid","Glutathione","Vitamin E"],free:[],use:"face"}
];
var USE={
 body:[["Cleanse","Wash and gently pat the skin dry."],["Apply","Take an adequate amount and massage gently until absorbed."],["Repeat","Use daily, or as directed on the pack."]],
 face:[["Wet","Wet your face with water."],["Cleanse","Massage a small amount onto the skin, avoiding the eyes."],["Rinse","Rinse well and pat dry."]],
 hair:[["Prepare","Start with clean, towel-dried or dry hair."],["Smooth","Warm a small amount between your palms and work it through lengths and ends."],["Style","Style as usual."]]
};
function slug(p){return (p.n+" "+p.d).toLowerCase().replace(/[^a-z0-9]+/g,"-").replace(/^-|-$/g,"")}
var SL=P.map(slug);
var STEPS=[
 {t:"Cleanse",p:5,x:"Start with a clean face. Wash with a gel cleanser and rinse."},
 {t:"Brighten",p:1,x:"Use the body lotion on areas that need an even-looking tone."},
 {t:"Moisturize",p:0,x:"Apply a cream or lotion after washing to keep skin soft."},
 {t:"Nourish hair",p:3,x:"Finish with the serum on dry hair, and add the daily tablet."}
];
var OFF=10,C=[
 {n:"Daily skincare combo",it:[0,2,5],img:SKIN},
 {n:"Daily hair care combo",it:[3,4],img:HAIR},
 {n:"Brightening combo",it:[1,5],img:null}];
C.forEach(function(c){c.base=c.it.reduce(function(t,i){return t+P[i].p},0);c.price=Math.round(c.base*(100-OFF))/100;c.d=c.it.map(function(i){return P[i].n+" "+P[i].d}).join(" + ")});
var cats=["All","Body Care","Face Care","Hair Care"],cur="All",cart={},tt,$=function(i){return document.getElementById(i)};
function vis(p){var t=p.n+" "+p.d;return '<div class="vis"><img src="'+FRONT[P.indexOf(p)]+'" alt="'+t+'"></div>'}
function money(n){return "₹"+n.toFixed(2)}
function rail(){
  var l=P.map(function(p,i){return{p:p,i:i}}).filter(function(o){return cur==="All"||o.p.c===cur});
  $("rail").innerHTML=l.map(function(o){var p=o.p,i=o.i,t=p.n+" "+p.d;return '<article class="card"><div class="pic"><a class="plink" href="#product-'+SL[i]+'" aria-label="View '+t+'"></a><span class="stk">In stock</span><img src="'+FRONT[i]+'" alt="'+t+'"><img class="bx" src="'+BOX[i]+'" alt="'+t+' box" loading="lazy"><button class="add" data-add="'+i+'">Add to cart</button></div><a class="name" href="#product-'+SL[i]+'">'+t+'</a><div class="price">'+money(p.p)+'</div></article>'}).join("");
  $("rail").scrollLeft=0;
  $("railTitle").textContent=cur==="All"?"Explore the collection":cur;
  $("showAll").hidden=cur==="All";
  nav();
}
function nav(){var r=$("rail");$("prev").style.opacity=r.scrollLeft<4?.45:1;$("next").style.opacity=r.scrollLeft+r.clientWidth>=r.scrollWidth-4?.45:1}
var tp={"Body Care":2,"Face Care":5,"Hair Care":4};
$("tiles").innerHTML=Object.keys(tp).map(function(c){var n=P.filter(function(p){return p.c===c}).length;return '<button class="tile'+''+'" data-cat="'+c+'">'+vis(P[tp[c]])+'<span class="lab caps"><b>'+c+'</b>'+n+' product'+(n>1?'s':'')+'</span></button>'}).join("");
var st=0;
function steps(){
  $("steps").innerHTML=STEPS.map(function(s,i){return '<button class="step" aria-expanded="'+(i===st)+'" data-step="'+i+'"><span class="no caps">0'+(i+1)+'</span><span class="t caps">'+s.t+'</span><p>'+s.x+'</p></button>'}).join("");
  var p=P[STEPS[st].p];$("stepVis").innerHTML=vis(p);$("stepTag").textContent=p.n+" · "+p.d;
}
var UGC=["/img/d97e3df549.jpg", "/img/c2df578fec.jpg", "/img/0c451dfda0.jpg", "/img/fd81872752.jpg", "/img/36531373cf.jpg", "/img/007dce91f3.jpg", "/img/4b37ac1d54.jpg", "/img/17f003aed6.jpg"];
var T=[{p:null},{p:2},{p:0},{p:5},{p:null},{p:3},{p:4},{p:null}].map(function(t,i){t.img=UGC[i];t.video="";t.by="";return t}),sact=1;
function stories(){
  var spk='<svg class="mute" width="26" height="18" viewBox="0 0 26 18" fill="none" stroke="currentColor" stroke-width="1.5" aria-hidden="true"><path d="M2 6h4l5-4v14l-5-4H2z"/><path d="M16 6l6 6M22 6l-6 6"/></svg>';
  $("tstrip").innerHTML=T.map(function(t,i){var p=t.p==null?null:P[t.p],nm=p?p.n+" "+p.d:"";
    var media=t.video?'<video src="'+t.video+'" poster="'+t.img+'" muted loop playsinline autoplay></video>'+spk+(t.by?'<span class="by">@'+t.by+'</span>':''):'<img src="'+t.img+'" alt="Customer video '+(i+1)+'" loading="lazy">';
    var info=p?'<div class="sinfo"><img src="'+FRONT[t.p]+'" alt="'+nm+'" loading="lazy"><div><a class="sn" href="#product-'+SL[t.p]+'">'+nm+'</a><button class="sa" data-add="'+t.p+'">Add to cart</button></div></div>':'';
    return '<article class="story'+(i===sact?' on':'')+'"><div class="sv">'+media+'</div><div class="sslot">'+info+'</div></article>'}).join("");
  $("tstrip").onclick=function(e){var st=e.target.closest(".story");if(!st)return;[].forEach.call($("tstrip").children,function(x){x.classList.toggle("on",x===st)})};
  $("sprev").onclick=function(){$("tstrip").scrollBy({left:-$("tstrip").clientWidth*.8,behavior:"smooth"})};
  $("snext").onclick=function(){$("tstrip").scrollBy({left:$("tstrip").clientWidth*.8,behavior:"smooth"})};
}
var ING={"Aquaxyl":"A moisturizing complex made from plant-derived sugars.","Filaggrin":"Named after a protein found naturally in the skin's outer layer, which is linked to the skin's natural moisturizing factors.","Ceramide":"Lipids found naturally in the skin's outer layer, commonly used in moisturizers.","Ceramide Complex":"A blend of ceramides, lipids found naturally in the skin's outer layer.","Kojic Acid Dipalmitate":"A stable, oil-soluble form of kojic acid, used in brightening skin care.","N-Butylresorcinol":"A resorcinol derivative used in brightening skin care.","Niacinamide":"A form of vitamin B3, widely used in skin care.","Alpha Arbutin":"A glycosylated form of hydroquinone, used in brightening skin care.","Betain":"An amino acid derivative, originally found in sugar beet, used as a humectant.","Oat Lipids":"Lipids from oats, used in moisturizing formulas.","Hyaluronic Acid":"A humectant that binds water, widely used in moisturizers.","Shea Butter":"A rich fat from the nuts of the shea tree, used as an emollient.","Vitamin E":"An antioxidant vitamin (tocopherol) common in skin and hair care.","Argan Oil":"An oil from the kernels of the argan tree, used in hair care.","Jojoba Oil":"A liquid wax from the seeds of the jojoba plant, used in skin and hair care.","Kojic Acid":"A compound made by fermentation, used in brightening skin care.","Lactic Acid":"An alpha hydroxy acid used for gentle exfoliation in skin care.","Glutathione":"A tripeptide antioxidant used in skin care."};
var HOW1={body:"Apply to clean, dry skin and massage until absorbed.",face:"Massage onto wet skin, avoiding the eyes, then rinse well.",hair:"Smooth a small amount through towel-dried or dry hair.",tablet:"Take as directed on the pack, or as advised by your healthcare professional."};
var INTRO={body:"Use as part of your daily routine, on clean, dry skin. Follow the directions printed on the pack.",face:"Use as part of your daily cleansing routine. Follow the directions printed on the pack.",hair:"Use after washing, on towel-dried or dry hair. Follow the directions printed on the pack.",tablet:"Take as directed on the pack, or as advised by your healthcare professional."};
var SUBOFF=10,GIFT=99,PAIR={0:2,1:5,2:0,3:4,4:3,5:1},ZP=[["50% 28%",1.9],["50% 72%",1.9],["18% 50%",2.2],["82% 50%",2.2],["50% 50%",1.5]];
var CSL=C.map(function(c){return c.n.toLowerCase().replace(/[^a-z0-9]+/g,"-").replace(/^-|-$/g,"")});
var pxSrc=[],pxSteps=[],pdpOn=false,homeY=0;
function qa(s){return[].slice.call($("pdp").querySelectorAll(s))}
function zk(src,k){var z=ZP[k%5];return '<img src="'+src+'" alt="" style="object-position:'+z[0]+';transform:scale('+z[1]+');transform-origin:'+z[0]+'">'}
function pcard(i){var p=P[i],t=p.n+" "+p.d;return '<article class="card"><div class="pic"><a class="plink" href="#product-'+SL[i]+'" aria-label="View '+t+'"></a><img src="'+FRONT[i]+'" alt="'+t+'"><img class="bx" src="'+BOX[i]+'" alt="" loading="lazy"><button class="add" data-add="'+i+'">Add to cart</button></div><a class="name" href="#product-'+SL[i]+'">'+t+'</a><div class="price">'+money(p.p)+'</div></article>'}
function ccard(i){var c=C[i],pic=c.img?'<img src="'+c.img+'" alt="'+c.n+'">':'<img class="h1" src="'+FRONT[c.it[0]]+'" alt=""><img class="h2" src="'+FRONT[c.it[1]]+'" alt="">';return '<article class="card"><div class="pic wide"><a class="plink" href="#combo-'+CSL[i]+'" aria-label="View '+c.n+'"></a><span class="stk">'+OFF+'% off</span>'+pic+'<button class="add" data-add="c'+i+'">Add combo to cart</button></div><a class="name" href="#combo-'+CSL[i]+'">'+c.n+'</a><div class="price"><s>'+money(c.base)+'</s> &nbsp;'+money(c.price)+'</div></article>'}
function xcard(kind,j){
  if(kind==="p"){var p=P[j];return '<div class="px-card"><img src="'+FRONT[j]+'" alt=""><div><div class="nm"><a href="#product-'+SL[j]+'">'+p.n+' '+p.d+'</a></div><div class="sb">'+p.s+'</div><div class="ac"><button data-add="'+j+'">Add to cart</button><b>'+money(p.p)+'</b></div></div></div>'}
  var c=C[j];return '<div class="px-card"><img src="'+(c.img||FRONT[c.it[0]])+'" alt=""><div><div class="nm"><a href="#combo-'+CSL[j]+'">'+c.n+'</a></div><div class="sb">'+c.it.length+' products, '+OFF+'% off</div><div class="ac"><button data-add="c'+j+'">Add to cart</button><b>'+money(c.price)+'</b></div></div></div>'}
function slideHtml(o,k,t){var on=k===0?" on":"";
  if(o.z)return '<div class="px-sl'+on+'"><img class="zm" src="'+o.s+'" alt="" style="object-position:'+o.z[0]+';transform:scale('+o.z[1]+');transform-origin:'+o.z[0]+'"></div>';
  if(o.s2)return '<div class="px-sl'+on+'"><img class="zm" style="width:50%" src="'+o.s+'" alt="'+t+'"><img class="zm" style="width:50%;left:50%" src="'+o.s2+'" alt=""></div>';
  return '<div class="px-sl'+on+'"><img class="bgb" src="'+o.s+'" alt=""><img class="fg" src="'+o.s+'" alt="'+t+'"></div>'}
function pxHtml(kind,i){
  var isP=kind==="p",p=isP?P[i]:null,d=isP?PD[i]:null,c=isP?null:C[i];
  var title=isP?p.n+" "+p.d:c.n,key=isP?String(i):"c"+i,size=isP?p.s:c.it.length+" products";
  var sl=isP?[{s:FRONT[i]},{s:BOX[i]},{s:FRONT[i],z:["50% 58%",2.3]},{s:BOX[i],z:["50% 42%",2.3]}]:(c.img?[{s:c.img}]:[{s:FRONT[c.it[0]],s2:FRONT[c.it[1]]}]).concat(c.it.map(function(x){return{s:FRONT[x]}}));
  pxSrc=isP?[BOX[i],FRONT[i]]:c.it.map(function(x){return BOX[x]});
  var desc=isP?d.desc:"This combo includes "+c.it.map(function(x){return P[x].n+" "+P[x].d}).join(", ").replace(/, ([^,]*)$/," and $1")+", together at "+OFF+"% off.";
  var priceH=isP?money(p.p):'<s>'+money(c.base)+'</s>'+money(c.price);
  var h='<div class="px"><div class="px-g">'+sl.map(function(o,k){return slideHtml(o,k,title)}).join("")+'<div class="px-th">'+sl.map(function(o,k){return '<button data-gimg="'+k+'" class="'+(k?"":"on")+'" aria-label="Show image '+(k+1)+'"><img src="'+o.s+'" alt=""></button>'}).join("")+'</div></div>';
  var partner=isP?xcard("p",PAIR[i]):xcard("c",(i+1)%C.length);
  var all="";
  if(isP)P.forEach(function(x,j){if(j!==i)all+=xcard("p",j)});else{C.forEach(function(x,j){if(j!==i)all+=xcard("c",j)});P.forEach(function(x,j){all+=xcard("p",j)})}
  h+='<div class="px-i"><h1 class="px-t">'+title+'</h1><div class="px-s caps">'+size+'</div><div class="px-p">'+priceH+'</div><p class="px-d">'+desc+'</p>';
  h+='<div class="opts'+(isP?"":" one")+'"><div class="opt on" data-opt="once" role="radio" aria-checked="true"><i></i><span>Buy once</span><b>'+money(isP?p.p:c.price)+'</b></div>'+(isP?'<div class="opt" data-opt="sub" role="radio" aria-checked="false"><i></i><span>Subscribe</span><b>'+money(Math.round(p.p*(100-SUBOFF))/100)+'</b><em>Save '+SUBOFF+'%</em></div>':"")+'</div>';
  h+='<div class="buyrow"><div class="qty2"><button data-q="-1" aria-label="Decrease quantity">\u2212</button><span id="pdQ">1</span><button data-q="1" aria-label="Increase quantity">+</button></div><button class="pd-add caps" data-addn="'+key+'" data-kind="'+kind+'">Add to cart</button></div>';
  h+='<div class="gift" role="checkbox" aria-checked="false"><i></i><span>Add gift bag</span><b>'+money(GIFT)+'</b></div>';
  h+='<div class="px-tabs"><button class="on" data-tab2="0">Complete the ritual</button><button data-tab2="1">Full collection</button></div><div id="pxT0">'+partner+'</div><div id="pxT1" hidden>'+all+'</div></div></div>';
  var hl=isP?d.hl:c.it.map(function(x){return P[x].p&&P[x].n+" "+P[x].d});
  if(isP){h+='<section class="px-sec"><div class="px-2 sel"><div class="px-im" id="selIm">'+zk(pxSrc[0],0)+'</div><div><div class="lb">The formula</div><ol>'+hl.map(function(x,k){return '<li><button data-sel="'+k+'" class="'+(k?"":"on")+'">'+x+'</button></li>'}).join("")+'</ol><p>'+d.desc+'</p></div></div></section>'}
  else{h+='<section class="px-sec"><div class="px-rh"><span>What\u2019s inside</span></div><div class="cgrid">'+c.it.map(pcard).join("")+'</div></section>'}
  h+='<div id="pxReels"></div>';
  var ings=[];(isP?[i]:c.it).forEach(function(x){PD[x].ing.forEach(function(n){if(!ings.some(function(a){return a[0]===n}))ings.push([n,isP?null:P[x].n])})});
  h+='<section class="px-sec"><div class="px-2 ig">'+(ings.length?'<div><div class="ig-h"><span id="igCt">1/'+ings.length+'</span><span><button data-ig="-1">Prev</button><button data-ig="1">Next</button></span></div><div class="ig-r" id="igR">'+ings.map(function(g,k){return '<div class="ig-c"><div class="px-im">'+zk(pxSrc[k%pxSrc.length],k+1)+'</div><div class="nm">'+g[0]+'</div><p>'+(ING[g[0]]||"")+'</p>'+(g[1]?'<div class="pl caps">From '+g[1]+'</div>':"")+'</div>'}).join("")+'</div></div>':'<div class="px-im" style="aspect-ratio:1.13">'+zk(pxSrc[0],4)+'</div>')+'<div class="ig-t"><div class="lb">Ingredients</div><p>'+(ings.length?'Key ingredients'+(isP?'':' across the combo')+', as shown on the pack. Ingredient notes are general information.':'Ingredient details are printed on the product pack.')+'</p><details><summary>'+title+' full ingredients</summary><p>'+(isP?'The complete ingredient list is printed on the product pack.':'The complete ingredient lists are printed on each product pack.')+'</p></details></div></div></section>';
  pxSteps=isP?(USE[d.use]||[["Directions",HOW1.tablet]]):c.it.map(function(x){return[P[x].d,HOW1[PD[x].use]]});
  var intro=isP?INTRO[d.use]:"Use the products together as part of your daily routine, as directed on each pack.";
  h+='<section class="px-sec"><div class="px-2 hw"><div class="big" id="hwBig"></div><div class="hw-t"><div class="lb">How to use</div><p class="intro">'+intro+'</p><div class="stp" id="hwStp"></div><div class="sd" id="hwSd"></div><div class="th4">'+pxSteps.map(function(s,k){return '<button data-hw="'+k+'" class="'+(k?"":"on")+'" aria-label="Step '+(k+1)+'">'+zk(pxSrc[k%pxSrc.length],k+2)+'<span>\u25B6</span></button>'}).join("")+'</div></div></div></section>';
  var faq=isP?[["Who is it for?",d.for+"."],["What size is it?",p.s+"."]]:[["What is in this combo?",c.it.map(function(x){return P[x].n+" "+P[x].d+" ("+P[x].s+")"}).join(", ")+"."],["Can I buy the products separately?","Yes. Every product in the combo is also sold on its own."],["How is the combo price worked out?","The combo price is "+OFF+"% off the total of the individual products ("+money(c.base)+")."]];
  if(isP){if(d.ing.length)faq.push(["What are the key ingredients?",d.ing.join(", ")+"."]);if(d.free.length)faq.push(["What is it free from?",d.free.join(", ")+"."]);faq.push(["Where can I find full details?","The complete ingredient list and directions are printed on the product pack."])}
  h+='<section class="px-sec"><div class="px-2 fq"><div class="px-im">'+zk(pxSrc[0],4)+'</div><div><h3>FAQS</h3>'+faq.map(function(f){return '<details><summary>'+f[0]+'</summary><p>'+f[1]+'</p></details>'}).join("")+'</div></div></section>';
  var more=isP?P.map(function(x,j){return j!==i?pcard(j):""}).join("")+C.map(function(x,j){return ccard(j)}).join(""):C.map(function(x,j){return j!==i?ccard(j):""}).join("")+P.map(function(x,j){return pcard(j)}).join("");
  h+='<section class="px-sec"><div class="px-rh"><span>You may also like</span><span><button data-rail="pxRail" data-dir="-1">Prev</button><button data-rail="pxRail" data-dir="1">Next</button></span></div><div class="rail" id="pxRail">'+more+'</div></section>';
  return h;
}
function hwShow(k){var s=pxSteps[k],n=pxSrc[k%pxSrc.length];
  $("hwBig").innerHTML=zk(n,k+2)+'<div class="ov"><div><small>STEP 0'+(k+1)+'</small><b>'+s[0]+'</b></div></div>';
  $("hwStp").textContent="Step 0"+(k+1)+" \u2014 "+s[0];$("hwSd").textContent=s[1];
  qa(".th4 button").forEach(function(b,j){b.classList.toggle("on",j===k)})}
function pxBind(){hwShow(0);var r=$("igR");if(r)r.onscroll=function(){var c=r.firstElementChild;$("igCt").textContent=(Math.min(r.children.length,Math.round(r.scrollLeft/(c.offsetWidth+6))+1))+"/"+r.children.length}}
function pxClick(e){
  var t=e.target.closest("button,.opt,.gift");if(!t)return;var d=t.dataset;
  if(d.q){var q=$("pdQ");q.textContent=Math.max(1,Math.min(10,+q.textContent+ +d.q))}
  else if(d.addn){var k=d.addn,o=document.querySelector("#pdp .opt.on");if(d.kind==="p"&&o&&o.dataset.opt==="sub")k+="s";cart[k]=(cart[k]||0)+ +$("pdQ").textContent;if(document.querySelector("#pdp .gift.on"))cart.g=(cart.g||0)+1;paint();drawer(true)}
  else if(d.gimg){var n=+d.gimg;qa(".px-sl").forEach(function(x,j){x.classList.toggle("on",j===n)});qa(".px-th button").forEach(function(x,j){x.classList.toggle("on",j===n)})}
  else if(d.sel){var m=+d.sel;$("selIm").innerHTML=zk(pxSrc[m%pxSrc.length],m);qa(".sel li button").forEach(function(x,j){x.classList.toggle("on",j===m)})}
  else if(d.tab2){$("pxT0").hidden=d.tab2!=="0";$("pxT1").hidden=d.tab2!=="1";qa(".px-tabs button").forEach(function(x){x.classList.toggle("on",x===t)})}
  else if(d.ig){var r=$("igR");r.scrollBy({left:+d.ig*(r.firstElementChild.offsetWidth+6),behavior:"smooth"})}
  else if(d.hw){hwShow(+d.hw)}
  else if(d.rail){var rr=$(d.rail);rr.scrollBy({left:+d.dir*rr.clientWidth*.8,behavior:"smooth"})}
  else if(t.classList.contains("opt")){qa(".opt").forEach(function(x){var on=x===t;x.classList.toggle("on",on);x.setAttribute("aria-checked",on)})}
  else if(t.classList.contains("gift")){var on2=t.classList.toggle("on");t.setAttribute("aria-checked",on2)}
}
function homeStories(){var s=$("stories");if(s.parentNode.id==="pxReels")$("routine").parentNode.insertBefore(s,$("routine"))}
var SHC=[["all","All"],["body-care","Body care"],["face-care","Face care"],["hair-care","Hair care"],["combos","Combos"]],shSlug="all",shSort="featured",offHome=false,VIEWS=["home","pdp","shp","abt"];
function shopItems(slug){var r=[];
  P.forEach(function(p,i){if(slug==="all"||(slug!=="combos"&&slug===p.c.toLowerCase().replace(/ /g,"-")))r.push({k:"p",i:i,price:p.p,name:p.n+" "+p.d})});
  if(slug==="all"||slug==="combos")C.forEach(function(c,i){r.push({k:"c",i:i,price:c.price,name:c.n})});
  if(shSort==="price-asc")r.sort(function(a,b){return a.price-b.price});
  else if(shSort==="price-desc")r.sort(function(a,b){return b.price-a.price});
  else if(shSort==="name")r.sort(function(a,b){return a.name<b.name?-1:1});
  return r}
function shopGrid(){return shopItems(shSlug).map(function(o){return o.k==="p"?pcard(o.i):ccard(o.i)}).join("")}
function shopHtml(){
  var cur=SHC.filter(function(x){return x[0]===shSlug})[0],n=shopItems(shSlug).length,sv=shSort;
  var tabs=SHC.map(function(x){var c=shopItems.call(null,x[0]).length;return '<a href="#shop-'+x[0]+'" class="'+(x[0]===shSlug?"on":"")+'">'+x[1]+'<sup>'+c+'</sup></a>'}).join("");
  var opts=[["featured","Featured"],["price-asc","Price, low to high"],["price-desc","Price, high to low"],["name","Name, A\u2013Z"]].map(function(o){return '<option value="'+o[0]+'"'+(o[0]===sv?" selected":"")+'>'+o[1]+'</option>'}).join("");
  return '<div class="sh-head"><h1 class="sh-t">'+(shSlug==="all"?"Shop all":cur[1])+'</h1><span class="caps sh-n">'+n+' product'+(n>1?"s":"")+'</span></div><div class="sh-bar"><nav class="sh-tabs" aria-label="Categories">'+tabs+'</nav><label class="sh-sort caps">Sort by <select id="shSort">'+opts+'</select></label></div><div class="sgrid" id="sgrid">'+shopGrid()+'</div>'}
document.addEventListener("change",function(e){if(e.target.id==="shSort"){shSort=e.target.value;$("sgrid").innerHTML=shopGrid()}});
function aboutHtml(){
  var L=[zk(BOX[2],0),zk(FRONT[0],2),zk(BOX[1],1)],R=[zk(BOX[3],1),zk(FRONT[5],3),zk(BOX[4],0)];
  var col=function(a){return '<div class="col" aria-hidden="true">'+a.map(function(x){return '<div>'+x+'</div>'}).join("")+'</div>'};
  return '<div class="ab"><section class="ab-1"><div class="lb caps">Our company</div><h1>About Vitmio</h1><div class="rule"></div><div class="ab-2"><div class="ab-im"><img src="'+SKIN+'" alt="Vitmio skincare products" style="object-position:50% 58%"></div><div class="ab-tx"><p><b>Focused products. Clear everyday care.</b></p><p>Vitmio Pharmaceuticals brings together a considered range of skincare, body-care, and hair-care products. The catalogue is designed to make formats, pack sizes, ingredients, and directions easier to understand.</p><p>We approach the customer experience with the same focus: useful product information, straightforward availability, and a clean path from discovery to checkout.</p></div></div></section>'
  +'<p class="ab-st">A focused personal-care company bringing clear product information and considered everyday care together.</p>'
  +'<section class="ab-s">'+col(L)+'<div class="ab-p"><div class="mark" role="img" aria-label="Vitmio">VITMIO</div><h2>Our story</h2><p><b>Building a considered personal-care catalogue.</b></p><p>Vitmio\u2019s story is reflected in a growing collection of focused products and a customer experience built around clarity.</p><p>As the catalogue develops, each product keeps its own identity, information, and intended place within an everyday routine. The story continues through the products and information presented across the catalogue.</p></div>'+col(R)+'</section>'
  +'<section class="ab-n"><h2 class="lb">Our purpose</h2><h3>Mission and vision</h3><div class="ab-g c2"><div class="ab-c"><span class="no">01</span><h4>Mission</h4><p>To make thoughtful personal-care products easier to discover and understand through clear information and a customer-centered experience.</p></div><div class="ab-c"><span class="no">02</span><h4>Vision</h4><p>To develop an accessible, focused catalogue that supports everyday skincare, body-care, and hair-care routines.</p></div></div></section>'
  +'<section class="ab-n"><h2 class="lb">What guides us</h2><h3>Values expressed through the experience.</h3><p class="ab-sub">Principles that guide how the current catalogue is presented and supported.</p><div class="ab-g c3"><div class="ab-c"><span class="no">01</span><h4>Thoughtful range</h4><p>A focused catalogue with clear product formats, pack information, and everyday-use guidance.</p></div><div class="ab-c"><span class="no">02</span><h4>Customer clarity</h4><p>Product information and availability are presented plainly so customers can make informed choices.</p></div><div class="ab-c"><span class="no">03</span><h4>Quality presentation</h4><p>A considered product experience, from the catalogue and packaging to service and support.</p></div></div></section>'
  +'<section class="ab-cta"><div class="lb caps">Explore Vitmio</div><h3>Find a product for your routine.</h3><p>Browse the current catalogue for product details, formats, pack sizes, pricing, and availability.</p><div class="btns" style="justify-content:center"><a class="btn caps" href="#shop-all">Shop products</a><a class="btn caps" href="#footer">Contact us</a></div></section>'
  +'<p class="ab-end caps">Vitmio Pharmaceuticals \u00B7 Thane, Maharashtra</p></div>'}
function route(){
  var h=location.hash.slice(1),m=/^(product|combo)-(.+)$/.exec(h),sm=/^shop-(.+)$/.exec(h),kind=null,i=-1;
  if(m){if(m[1]==="product"){kind="p";i=SL.indexOf(m[2])}else{kind="c";i=CSL.indexOf(m[2])}}
  var to=function(v,t){if(!offHome)homeY=window.scrollY;offHome=true;showView(v);document.title=t+" | Vitmio";window.scrollTo(0,0)};
  if(i>-1){homeStories();to("pdp",kind==="p"?P[i].n+" "+P[i].d:C[i].n);$("pdp").innerHTML=pxHtml(kind,i);$("pxReels").appendChild($("stories"));pdpOn=true;document.body.classList.add("onpdp");document.body.classList.remove("pscroll");pxBind();return}
  pdpOn=false;document.body.classList.remove("onpdp","pscroll");homeStories();
  if(sm&&SHC.some(function(x){return x[0]===sm[1]})){shSlug=sm[1];$("shp").innerHTML=shopHtml();to("shp",shSlug==="all"?"Shop all":SHC.filter(function(x){return x[0]===shSlug})[0][1]);return}
  if(h==="about"){$("abt").innerHTML=aboutHtml();to("abt","About Vitmio");return}
  var was=offHome;offHome=false;showView("home");document.title="Vitmio: skin and hair care";
  var el=h&&document.getElementById(h);
  if(el)el.scrollIntoView();else if(was)window.scrollTo(0,homeY);
}
function showView(v){VIEWS.forEach(function(x){$(x).hidden=x!==v})}
window.addEventListener("hashchange",route);
window.addEventListener("scroll",function(){if(pdpOn)document.body.classList.toggle("pscroll",window.scrollY>window.innerHeight*.7)},{passive:true});
$("pdp").addEventListener("click",pxClick);
function item(k){
  if(k==="g")return{n:"Gift bag",d:"Add-on",p:GIFT,v:'<div class="vis" style="display:grid;place-items:center;font:600 10px var(--f);letter-spacing:.1em">GIFT</div>'};
  var sub=/s$/.test(k);if(sub)k=k.slice(0,-1);
  if(k.charAt(0)==="c"){var c=C[+k.slice(1)];return{n:c.n,d:c.d,p:c.price,v:cvis(c)}}
  var p=P[k];return{n:p.n,d:p.d+(sub?" \u00B7 Subscribe & save":""),p:sub?Math.round(p.p*(100-SUBOFF))/100:p.p,v:vis(p)}}
function drawer(on){$("drawer").classList.toggle("on",on);$("veil").classList.toggle("on",on);$("drawer").setAttribute("aria-hidden",!on)}
function cvis(c){return c.img?'<div class="vis"><img src="'+c.img+'" alt="'+c.n+'"></div>':vis(P[c.it[0]])}

function paint(){
  var k=Object.keys(cart),n=0,t=0;
  $("lines").innerHTML=k.length?k.map(function(i){var p=item(i),q=cart[i];n+=q;t+=q*p.p;return '<div class="line">'+p.v+'<div><div class="caps">'+p.n+'</div><div style="color:var(--muted)">'+p.d+'</div><div class="qty"><button data-dec="'+i+'" aria-label="Decrease">−</button><span>'+q+'</span><button data-inc="'+i+'" aria-label="Increase">+</button></div></div><div>'+money(p.p*q)+'</div></div>'}).join(""):'<p class="empty caps">Your cart is currently empty</p>';
  $("count").textContent=n;$("total").textContent=money(t);
}
function combos(){
  $("offTxt").textContent="Save "+OFF+"% on every combo";
  $("split").innerHTML=[0,1].map(function(i){var c=C[i];return '<article class="sp"><img src="'+c.img+'" alt="'+c.n+'"><div class="sp-copy"><h2>'+c.n+'</h2><p class="caps">'+OFF+'% off &nbsp;<s>'+money(c.base)+'</s>&nbsp; '+money(c.price)+'</p><a class="btn" href="#combo-'+CSL[i]+'">Shop now</a></div></article>'}).join("");
  $("cgrid").innerHTML=C.map(function(c,i){var pic=c.img?'<img src="'+c.img+'" alt="'+c.n+'">':'<img class="h1" src="'+FRONT[c.it[0]]+'" alt=""><img class="h2" src="'+FRONT[c.it[1]]+'" alt="">';return '<article class="card"><div class="pic wide"><a class="plink" href="#combo-'+CSL[i]+'" aria-label="View '+c.n+'"></a><span class="stk">'+OFF+'% off</span>'+pic+'<button class="add" data-add="c'+i+'">Add combo to cart</button></div><a class="name" href="#combo-'+CSL[i]+'">'+c.n+'</a><div class="cdesc">'+c.d+'</div><div class="price"><s>'+money(c.base)+'</s> &nbsp;'+money(c.price)+'</div></article>'}).join("");
}
function toast(m){var d=document.createElement("div");d.textContent=m;d.setAttribute("role","status");d.style.cssText="position:fixed;left:50%;bottom:calc(20px + env(safe-area-inset-bottom,0px));transform:translateX(-50%);background:var(--ink);color:var(--bg);padding:12px 18px;z-index:60;max-width:90vw";document.body.appendChild(d);setTimeout(function(){d.remove()},2000)}
document.addEventListener("click",function(e){
  var t=e.target.closest("[data-add],#showAll,[data-tab],[data-cat],[data-filter],[data-step],[data-inc],[data-dec],[data-toast],#cartBtn,#close,#veil,#checkout,#prev,#next");if(!t)return;
  var d=t.dataset;
  if(d.add){cart[d.add]=(cart[d.add]||0)+1;paint();drawer(true)}
  else if(d.inc){cart[d.inc]++;paint()}
  else if(d.dec){if(--cart[d.dec]<1)delete cart[d.dec];paint()}
  else if(d.tab){cur=d.tab;rail()}
  else if(t.id==="showAll"){cur="All";rail()}
  else if(d.cat){location.hash="shop-"+d.cat.toLowerCase().replace(/ /g,"-")}
  else if(d.filter){cur=d.filter;rail()}
  else if(d.step){st=+d.step;steps()}
  else if(d.toast){toast(d.toast)}
  else if(t.id==="cartBtn")drawer(true);
  else if(t.id==="close"||t.id==="veil")drawer(false);
  else if(t.id==="checkout")0;
  else if(t.id==="prev")$("rail").scrollBy({left:-$("rail").clientWidth*.8,behavior:"smooth"});
  else if(t.id==="next")$("rail").scrollBy({left:$("rail").clientWidth*.8,behavior:"smooth"});
});
document.addEventListener("keydown",function(e){if(e.key==="Escape")drawer(false)});
$("subForm").addEventListener("submit",function(e){e.preventDefault();toast("Thank you for subscribing");e.target.reset()});
$("rail").addEventListener("scroll",nav);combos();rail();stories();steps();paint();route();

// Checkout. DB_ID maps the design's product order to products.id in the database.
$("coForm").addEventListener("submit",async function(e){
  e.preventDefault();
  var keys=Object.keys(cart),btn=$("checkout");
  if(!keys.length)return toast("Your cart is empty");
  if(keys.some(function(k){return !/^\d+$/.test(k)}))return toast("Online payment for combos, gift bags and subscriptions is not available yet");
  var customer=Object.fromEntries(new FormData(e.target));
  var post=function(u,b){return fetch(u,{method:"POST",headers:{"Content-Type":"application/json"},body:JSON.stringify(b)})};
  btn.disabled=true;
  try{
    var res=await post("/api/orders",{customer:customer,items:keys.map(function(k){return{id:DB_ID[k],quantity:cart[k]}})});
    if(!res.ok)throw 0;
    var o=await res.json();
    new Razorpay({key:o.key,order_id:o.orderId,amount:o.amount,currency:"INR",name:"Vitmio",
      prefill:{name:customer.name,email:customer.email,contact:customer.phone},
      handler:async function(pay){
        var v=await post("/api/verify",pay);
        if(!v.ok)return toast("Payment not verified. Please contact support.");
        keys.forEach(function(k){delete cart[k]});paint();toast("Payment successful. Thank you!");
      }}).open();
  }catch(err){toast("Checkout failed. Please try again.")}
  finally{btn.disabled=false}
});

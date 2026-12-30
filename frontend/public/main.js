// Loads product images from S3 (through the API), then starts the site
(async function(){
  try{
    var r=await fetch("/api/products",{signal:AbortSignal.timeout(2500)});
    if(r.ok){var rows=await r.json();window.S3IMG=[1,4,2,5,6,3].map(function(id){var p=rows.find(function(x){return x.id===id});return p&&p.image_url})}
  }catch(e){}
  var s=document.createElement("script");s.src="/app.js";document.body.appendChild(s);
})();

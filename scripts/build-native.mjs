import {mkdir,copyFile,readFile,writeFile,rm} from 'node:fs/promises';
await rm('www',{recursive:true,force:true});
await mkdir('www/vendor',{recursive:true});
let html=await readFile('index.html','utf8');
html=html.replace('</body>', '<script>document.documentElement.dataset.nativeBuild="ios";</script></body>');
let cfg=null;
try{cfg=JSON.parse(await readFile('auth.config.json','utf8'));}catch(e){if(e.code!=='ENOENT')throw e;}
if(cfg){
 const u=new URL(cfg.url);
 if(u.protocol!=='https:'||! /^[a-z0-9]+\.supabase\.co$/.test(u.hostname)||u.origin!==cfg.url||typeof cfg.publishableKey!=='string'||!cfg.publishableKey.startsWith('sb_publishable_'))throw Error('Invalid public auth configuration');
 html=html.replace("connect-src 'none'","connect-src "+u.origin);
}
const auth=await readFile('scripts/account-auth.js','utf8');
html=html.replace('</body>','<script>window.financeAccountConfig='+JSON.stringify(cfg).replace(/</g,'\\u003c')+';</script><script src="./account-auth.js"></script></body>');
await writeFile('www/account-auth.js',auth);
await writeFile('www/index.html',html);
for(const f of ['manifest.webmanifest','icon.png','vendor/pdf.min.mjs','vendor/pdf.worker.min.mjs'])await copyFile(f,'www/'+f);

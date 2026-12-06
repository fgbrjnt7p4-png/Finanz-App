import {mkdir,cp,rm} from 'node:fs/promises';
await rm('www',{recursive:true,force:true});
await mkdir('www',{recursive:true});
for(const p of ['index.html','manifest.webmanifest','icon.png','sw.js','vendor']) await cp(p,'www/'+p,{recursive:true});

import {readFile,access} from 'node:fs/promises';
import vm from 'node:vm';
const html=await readFile('index.html','utf8');
let count=0;
for(const m of html.matchAll(/<script\b([^>]*)>([\s\S]*?)<\/script>/gi)){
 if(/\bsrc\s*=/.test(m[1]))continue;
 new vm.Script(m[2],{filename:'inline-'+(++count)+'.js'});
}
const ids=[...html.matchAll(/\bid="([^"]+)"/g)].map(m=>m[1]);
if(new Set(ids).size!==ids.length)throw Error('Duplicate literal IDs');
for(const p of ['manifest.webmanifest','icon.png','sw.js','vendor/pdf.min.mjs','vendor/pdf.worker.min.mjs'])await access(p);
new vm.Script(await readFile('sw.js','utf8'),{filename:'sw.js'});
const manifest=JSON.parse(await readFile('manifest.webmanifest','utf8'));
if(manifest.start_url!=='./'||manifest.scope!=='./')throw Error('Unexpected app navigation scope');
if(manifest.display!=='standalone')throw Error('App must support standalone display');
if(!Array.isArray(manifest.icons)||!manifest.icons.length)throw Error('Missing app icons');
for(const icon of manifest.icons){
 if(typeof icon.src!=='string'||!/^\.\/[a-zA-Z0-9._/-]+$/.test(icon.src)||icon.src.split('/').includes('..'))throw Error('Invalid local icon path');
 await access(icon.src);
}
const worker=await readFile('sw.js','utf8');
for(const asset of ['index.html','manifest.webmanifest','icon.png','vendor/pdf.min.mjs','vendor/pdf.worker.min.mjs']){
 if(!worker.includes("'./"+asset+"'"))throw Error('Offline asset missing: '+asset);
}
JSON.parse(await readFile('capacitor.config.json','utf8'));
console.log('Static checks passed:',count,'inline scripts. No runtime or security assurance.');

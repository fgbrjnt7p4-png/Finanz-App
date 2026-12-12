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
JSON.parse(await readFile('manifest.webmanifest','utf8'));
JSON.parse(await readFile('capacitor.config.json','utf8'));
console.log('Static checks passed:',count,'inline scripts. No runtime or security assurance.');

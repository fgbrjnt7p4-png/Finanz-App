import {mkdir,copyFile,readFile,writeFile,rm} from 'node:fs/promises';
await rm('www',{recursive:true,force:true});
await mkdir('www/vendor',{recursive:true});
let html=await readFile('index.html','utf8');
html=html.replace('</body>', '<script>document.documentElement.dataset.nativeBuild="ios";</script></body>');
await writeFile('www/index.html',html);
for(const f of ['manifest.webmanifest','icon.png','vendor/pdf.min.mjs','vendor/pdf.worker.min.mjs'])await copyFile(f,'www/'+f);

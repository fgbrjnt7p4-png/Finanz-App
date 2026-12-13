import {test} from 'node:test';
import assert from 'node:assert/strict';
import vm from 'node:vm';
import {readFile} from 'node:fs/promises';
const source=await readFile(new URL('../sw.js',import.meta.url),'utf8');
const scope='https://example.test/Finanz-App/';
function setup(network){
 const handlers={};
 const cached=new Response('offline app');
 const context={URL,Response,fetch:network,caches:{match:async()=>cached,open:async()=>({put:async()=>{}})},self:{registration:{scope},addEventListener:(name,fn)=>handlers[name]=fn}};
 vm.runInNewContext(source,context);
 return async (url=scope,method='GET')=>{
  let result;
  handlers.fetch({request:{url,method,mode:'navigate'},respondWith:p=>result=p});
  return result;
 };
}
test('network failure uses cached shell',async()=>{
 const run=setup(async()=>{throw Error('offline')});
 assert.equal(await (await run()).text(),'offline app');
});
test('temporary server failure uses cached shell',async()=>{
 const run=setup(async()=>new Response('unavailable',{status:503}));
 assert.equal(await (await run()).text(),'offline app');
});
test('successful navigation uses network response',async()=>{
 const run=setup(async()=>new Response('online app',{headers:{'content-type':'text/html'}}));
 assert.equal(await (await run()).text(),'online app');
});
test('query callback server errors are not replaced',async()=>{
 const run=setup(async()=>new Response('unavailable',{status:503}));
 assert.equal((await run(scope+'?code=test')).status,503);
});
test('external requests and POST are not intercepted',async()=>{
 const run=setup(async()=>{throw Error('unexpected fetch')});
 assert.equal(await run('https://other.test/'),undefined);
 assert.equal(await run(scope,'POST'),undefined);
});

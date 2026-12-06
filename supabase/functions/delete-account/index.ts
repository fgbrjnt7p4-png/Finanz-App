import { createClient } from "npm:@supabase/supabase-js@2";
const origin = "https://fgbrjnt7p4-png.github.io";
Deno.serve(async (req) => {
  const headers = {"Access-Control-Allow-Origin":origin,"Access-Control-Allow-Headers":"authorization, apikey, content-type, x-client-info","Access-Control-Allow-Methods":"POST, OPTIONS","Content-Type":"application/json","Cache-Control":"no-store","Vary":"Origin"};
  const reply=(status:number,body:unknown)=>new Response(JSON.stringify(body),{status,headers});
  if(req.headers.get("origin")!==origin)return reply(403,{error:"origin"});
  if(req.method==="OPTIONS")return new Response(null,{status:204,headers});
  if(req.method!=="POST")return reply(405,{error:"method"});
  try {
    const token=req.headers.get("authorization")?.match(/^Bearer (.+)$/i)?.[1];
    if(!token)return reply(401,{error:"authentication"});
    if(!req.headers.get("content-type")?.toLowerCase().startsWith("application/json"))return reply(415,{error:"content_type"});
    const reader=req.body?.getReader();if(!reader)return reply(400,{error:"body"});
    const decoder=new TextDecoder();let raw="",size=0;
    try{while(true){const {done,value}=await reader.read();if(done)break;size+=value.byteLength;if(size>4096){await reader.cancel();return reply(413,{error:"body_too_large"});}raw+=decoder.decode(value,{stream:true});}raw+=decoder.decode();}finally{reader.releaseLock();}
    const body=JSON.parse(raw);
    if(!body||typeof body!=="object"||body.confirmation!=="DELETE_ACCOUNT")return reply(400,{error:"confirmation"});
    const url=Deno.env.get("SUPABASE_URL");
    const serviceKey=Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
    if(!url||!serviceKey)return reply(503,{error:"service_unavailable"});
    const admin=createClient(url,serviceKey,{auth:{persistSession:false,autoRefreshToken:false}});
    const {data,error}=await admin.auth.getUser(token);
    if(error||!data.user)return reply(401,{error:"authentication"});
    // This endpoint is deliberately disabled until a server-verified recent
    // reauthentication and MFA policy has been implemented and tested.
    return reply(503,{error:"account_deletion_not_enabled"});
  } catch {return reply(400,{error:"request_failed"});}
});

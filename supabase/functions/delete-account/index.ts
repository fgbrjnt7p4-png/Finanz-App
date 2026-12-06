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
    // Deployment remains disabled by default; do not enable before staging tests.
    if(Deno.env.get("ENABLE_ACCOUNT_DELETION")!=="true")return reply(503,{error:"account_deletion_not_enabled"});
    const publicKey=Deno.env.get("SUPABASE_ANON_KEY");
    if(!publicKey)return reply(503,{error:"service_unavailable"});
    if(typeof body.password!=="string"||body.password.length<1||body.password.length>1024||!data.user.email)return reply(400,{error:"reauthentication_required"});
    const limit=await admin.rpc("consume_deletion_attempt",{p_user_id:data.user.id});
    if(limit.error)return reply(503,{error:"rate_limit_unavailable"});
    if(limit.data!==true)return reply(429,{error:"too_many_attempts"});
    const fresh=createClient(url,publicKey,{auth:{persistSession:false,autoRefreshToken:false,detectSessionInUrl:false}});
    const signed=await fresh.auth.signInWithPassword({email:data.user.email,password:body.password});
    if(signed.error||signed.data.user?.id!==data.user.id||!signed.data.session)return reply(403,{error:"reauthentication_failed"});
    try {
      const factors=await fresh.auth.mfa.listFactors();
      if(factors.error)return reply(503,{error:"factor_check_failed"});
      const verified=factors.data.all.filter(f=>f.status==="verified");
      if(verified.length){
        const factor=verified.find(f=>f.id===body.factorId&&f.factor_type==="totp");
        if(!factor||typeof body.code!=="string"||!/^\d{6}$/.test(body.code))return reply(403,{error:"mfa_required"});
        const challenge=await fresh.auth.mfa.challenge({factorId:factor.id});
        if(challenge.error)return reply(403,{error:"mfa_failed"});
        const check=await fresh.auth.mfa.verify({factorId:factor.id,challengeId:challenge.data.id,code:body.code});
        if(check.error)return reply(403,{error:"mfa_failed"});
        const assurance=await fresh.auth.mfa.getAuthenticatorAssuranceLevel();
        if(assurance.error||assurance.data.currentLevel!=="aal2")return reply(403,{error:"mfa_failed"});
      }
      const cascade=await admin.rpc("deletion_cascade_ready");
      if(cascade.error||cascade.data!==true)return reply(503,{error:"cascade_not_verified"});
      // Independent destructive-operation gate. Keep unset until staging acceptance.
      if(Deno.env.get("ENABLE_DESTRUCTIVE_ACCOUNT_DELETE")!=="true")return reply(503,{error:"deletion_safety_gate_pending"});
      const id=data.user.id;
      const deleted=await admin.auth.admin.deleteUser(id,false);
      if(deleted.error)return reply(503,{error:"deletion_not_confirmed"});
      const remaining=await admin.from("finance_backups").select("user_id",{count:"exact",head:true}).eq("user_id",id);
      if(remaining.error||remaining.count!==0)return reply(503,{error:"deletion_verification_pending"});
      return reply(200,{deleted:true});
    } finally {await fresh.auth.signOut({scope:"local"}).catch(()=>{});}
  } catch {return reply(400,{error:"request_failed"});}
});

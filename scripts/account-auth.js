(function(){
'use strict';
const cfg=window.financeAccountConfig;
const lock=document.getElementById('lock'), gate=document.createElement('section');
gate.id='accountGate';gate.className='card';gate.style.cssText='max-width:440px;margin:calc(30px + env(safe-area-inset-top,0px)) auto;padding:24px';
document.body.prepend(gate);
let verified=false,mode='login',busyAuth=false,recoveryToken=null;
const el=(tag,txt)=>{const e=document.createElement(tag);e.textContent=txt;return e;};
async function request(path,body,token){
 const response=await fetch(cfg.url+'/auth/v1/'+path,{method:path==='user'?'PUT':'POST',headers:{apikey:cfg.publishableKey,'Content-Type':'application/json',...(token?{Authorization:'Bearer '+token}:{})},body:JSON.stringify(body),credentials:'omit',cache:'no-store',redirect:'error',referrerPolicy:'no-referrer'});
 if(!response.ok)throw Error('Anfrage fehlgeschlagen. Bitte Angaben prüfen oder später erneut versuchen.');
 return response.json();
}
function display(){
 gate.hidden=verified;lock.hidden=!verified;
 if(verified)return;
 gate.replaceChildren(el('h1','Meine Finanzen'),el('p','Dein Benutzerkonto. Deine Finanzdaten bleiben lokal verschlüsselt.'));
 if(!cfg){gate.append(el('p','Der Anmeldedienst ist noch nicht eingerichtet.'));return;}
 const titles={login:'Anmelden',signup:'Konto erstellen',confirm:'E-Mail bestätigen',recover:'Passwort vergessen',code:'Wiederherstellungscode',newpass:'Neues Kontopasswort'};
 gate.append(el('h2',titles[mode]));
 const form=el('form',''),email=el('input',''),pass=el('input',''),code=el('input',''),status=el('p','');status.setAttribute('role','status');
 email.type='email';email.required=true;email.autocomplete='email';email.setAttribute('aria-label','E-Mail-Adresse');email.placeholder='E-Mail-Adresse';
 pass.type='password';pass.required=true;pass.minLength=mode==='login'?1:12;pass.autocomplete=mode==='login'?'current-password':'new-password';pass.placeholder='Kontopasswort';pass.setAttribute('aria-label','Kontopasswort');
 code.required=true;code.autocomplete='one-time-code';code.inputMode='numeric';code.placeholder='Code aus der E-Mail';code.setAttribute('aria-label','Bestätigungscode');
 if(mode!=='newpass')form.append(email);
 if(['login','signup','newpass'].includes(mode))form.append(pass);
 if(['confirm','code'].includes(mode))form.append(code);
 const submit=el('button',titles[mode]);submit.className='primary';form.append(submit);gate.append(form,status);
 const links=[['login','Zur Anmeldung'],['signup','Konto erstellen'],['confirm','E-Mail-Code eingeben'],['recover','Passwort vergessen?'],['code','Wiederherstellungscode eingeben']];
 for(const [m,label] of links){if(m===mode)continue;const b=el('button',label);b.type='button';b.onclick=()=>{if(busyAuth)return;recoveryToken=null;mode=m;display();};gate.append(b);}
 form.onsubmit=async e=>{e.preventDefault();if(busyAuth)return;busyAuth=true;submit.disabled=true;
 try{
 const address=email.value.trim();
 if(mode==='signup'){await request('signup',{email:address,password:pass.value});mode='confirm';display();}
 else if(mode==='confirm'){await request('verify',{email:address,token:code.value.trim(),type:'signup'});mode='login';display();}
 else if(mode==='recover'){await request('recover',{email:address});mode='code';display();}
 else if(mode==='code'){const r=await request('verify',{email:address,token:code.value.trim(),type:'recovery'});if(!r.access_token)throw Error('Kein Wiederherstellungstoken');recoveryToken=r.access_token;mode='newpass';display();}
 else if(mode==='newpass'){if(!recoveryToken)throw Error('Code erneut anfordern');await request('user',{password:pass.value},recoveryToken);recoveryToken=null;mode='login';display();}
 else {const r=await request('token?grant_type=password',{email:address,password:pass.value});if(!r.user?.email_confirmed_at||!r.access_token)throw Error('E-Mail zuerst bestätigen');verified=true;gate.hidden=true;gate.replaceChildren();lock.hidden=false;}
 }catch(err){status.textContent='Anmeldung oder Anfrage nicht erfolgreich. Bitte Angaben prüfen.';}finally{pass.value='';code.value='';busyAuth=false;submit.disabled=false;}
 };
}
display();
})();

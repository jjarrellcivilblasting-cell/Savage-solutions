import {boardFeet, logScale, jobQuote, labor} from '/calculators.js';
import {localize,onLanguageChange} from '/i18n.js';
import {trades, calculators, extraCalculators} from '/trade-catalog.js';
const $=id=>document.getElementById(id);
const text=(id,value)=>{$(id).textContent=value;};
let aiEnabled=false, signedIn=false, busy=false, messages=[], latestQuote=null, backgroundUrl=null;
const money=n=>new Intl.NumberFormat('en-US',{style:'currency',currency:'USD'}).format(n);
function status(id,message,error=false){text(id,message);$(id).classList.toggle('error',error);}
function updateChat(){ $('solve').disabled=!aiEnabled || !signedIn || busy; $('newChat').disabled=busy; $('logout').disabled=busy; updateVoiceControls(); }
async function api(path, data) {
  const response=await fetch(path,{method:data===undefined?'GET':'POST',credentials:'same-origin',headers:data===undefined?{}:{'Content-Type':'application/json'},body:data===undefined?undefined:JSON.stringify(data),signal:AbortSignal.timeout(30000)});
  let result;try{result=await response.json();}catch{throw new Error('Server returned an invalid response. Please try again.');}
  if(!response.ok){if(response.status===401){signedIn=false;aiEnabled=false;authUI();}throw new Error(result.error || 'Request failed.');}return result;
}
function authUI(){ $('loginPanel').hidden=signedIn;$('logout').hidden=!signedIn;status('aiStatus',!signedIn?'Sign in to use AI chat.':aiEnabled?'AI is ready.':'AI is not enabled yet. Calculators and projects are ready.');updateChat(); }
async function session(){try{const result=await api('/api/session');signedIn=true;aiEnabled=result.aiEnabled;}catch{signedIn=false;aiEnabled=false;}authUI();}
$('loginForm').onsubmit=async event=>{
  event.preventDefault();const button=event.submitter;button.disabled=true;
  try{await api('/api/login',{key:$('accessKey').value});$('accessKey').value='';await session();status('loginStatus','Signed in.');}
  catch(error){status('loginStatus',error.message,true);}finally{button.disabled=false;}
};
$('logout').onclick=async()=>{stopVoice();try{await api('/api/logout',{});signedIn=false;aiEnabled=false;messages=[];lastReply='';readReplies=false;$('chatLog').replaceChildren();authUI();status('loginStatus','Signed out.');}catch(error){status('chatStatus',error.message,true);}};
function showPage(){
  const requested=location.hash.slice(1) || 'home';const name=['home','tools','work','yard','projects','feedback','reports'].includes(requested)?requested:'home';
  document.querySelectorAll('.page').forEach(page=>page.classList.toggle('active',page.id===name));
  document.querySelectorAll('.nav button').forEach(button=>{if(button.dataset.page===name)button.setAttribute('aria-current','page');else button.removeAttribute('aria-current');});
  $('main').focus({preventScroll:true});window.scrollTo(0,0);
}
document.querySelectorAll('.goto').forEach(button=>button.onclick=()=>{if(location.hash===`#${button.dataset.page}`)showPage();else location.hash=button.dataset.page;});
window.addEventListener('hashchange',showPage);showPage();
const tradeSelect=$('tradeSelect'), toolSearch=$('toolSearch'), tradeGrid=$('tradeToolGrid');
for(const trade of trades){const option=document.createElement('option');option.value=trade.id;option.textContent=trade.name;tradeSelect.append(option);}
const originalButtons=new Map([...tradeGrid.querySelectorAll('.tool')].map(button=>[button.dataset.tool,button]));
for(const tool of extraCalculators){
  const definition=calculators.find(item=>item.id===tool.id);
  const button=document.createElement('button');button.type='button';button.className='card tool';button.dataset.tool=tool.id;
  const title=document.createElement('b');title.textContent=definition.name;
  const subtitle=document.createElement('small');subtitle.textContent=definition.description;
  button.append(title,subtitle);originalButtons.set(tool.id,button);
  const panel=document.createElement('div');panel.id=tool.id;panel.className='toolbox';
  const heading=document.createElement('h2');heading.textContent=definition.name;panel.append(heading);
  const fields=document.createElement('div');fields.className='row';
  const inputs=tool.inputs.map(([label,unit,initial],index)=>{
    const wrapper=document.createElement('label');wrapper.textContent=label+' ('+unit+')';
    const input=document.createElement('input');input.type='number';input.min='0';input.max='10000000';input.step='any';input.value=initial;input.id=tool.id+'-input-'+index;
    wrapper.append(input);fields.append(wrapper);return input;
  });panel.append(fields);
  const action=document.createElement('button');action.type='button';action.className='red';action.textContent='CALCULATE';panel.append(action);
  const output=document.createElement('div');output.className='metric';output.setAttribute('role','status');output.setAttribute('aria-live','polite');output.textContent='Result: ';
  const value=document.createElement('strong');value.textContent='—';output.append(value);panel.append(output);
  const note=document.createElement('p');note.textContent=tool.detail;panel.append(note);
  action.onclick=()=>{
    try{
      const numbers=inputs.map(input=>{if(input.value.trim()==='')throw Error('Enter all dimensions.');const n=Number(input.value);if(!Number.isFinite(n)||n<0||n>10000000)throw Error('Use nonnegative dimensions up to 10,000,000.');return n;});
      if((tool.id==='slope'&&numbers[1]===0)||(tool.id==='tank'&&numbers.some(n=>n===0)))throw Error('Run and cylinder dimensions must be greater than zero.');
      if(tool.id==='pavers'&&numbers[2]>100)throw Error('Use a waste allowance of 0–100%.');
      if(tool.id==='aggregate'&&(numbers[3]===0||numbers[3]>4))throw Error('Enter a realistic bulk density greater than 0 and up to 4 tons per cubic yard.');
      const result=tool.compute(numbers);if(!Number.isFinite(result))throw Error('Invalid result.');
      value.textContent=result.toLocaleString('en-US',{maximumFractionDigits:3})+' '+tool.unit;
    }catch(error){value.textContent=error.message;}
  };
  $('extraToolboxes').append(panel);
}
function openTool(id){
  document.querySelectorAll('.toolbox').forEach(box=>box.classList.toggle('active',box.id===id));
  const box=$(id);if(!box)return;box.querySelector('input')?.focus({preventScroll:true});
  box.scrollIntoView({behavior:matchMedia('(prefers-reduced-motion: reduce)').matches?'auto':'smooth',block:'start'});
}
function renderTradeTools(){
  const trade=tradeSelect.value,query=toolSearch.value.trim().toLowerCase();
  const matching=calculators.filter(tool=>(trade==='all'||tool.trades.includes(trade))&&(!query||[tool.name,localize(tool.name),tool.description,localize(tool.description),...tool.trades.flatMap(id=>{const name=trades.find(t=>t.id===id)?.name||'';return [name,localize(name)];})].join(' ').toLowerCase().includes(query)));
  tradeGrid.replaceChildren(...matching.map(tool=>originalButtons.get(tool.id)));
  $('tradeSummary').textContent=matching.length+' calculator'+(matching.length===1?'':'s')+' available'+(trade==='all'?' across all trades':' for '+trades.find(t=>t.id===trade).name)+'. More tools will be added.';
  for(const button of tradeGrid.querySelectorAll('.tool'))button.onclick=()=>openTool(button.dataset.tool);
}
tradeSelect.addEventListener('change',renderTradeTools);toolSearch.addEventListener('input',renderTradeTools);renderTradeTools();
function calculate(button,result,fn){$(result).setAttribute('role','status');$(result).setAttribute('aria-live','polite');$(button).onclick=()=>{try{status(result,fn());}catch(error){status(result,error.message,true);}};}
const values=(...ids)=>ids.map(id=>$(id).value);
calculate('boardCalc','boardResult',()=>`${boardFeet(...values('bt','bw','bl','bq')).toFixed(1)} bd ft`);
calculate('logCalc','logResult',()=>`${logScale(...values('ld','ll')).toFixed(1)} bd ft (Doyle estimate)`);
calculate('jobCalc','jobResult',()=>{latestQuote=null;$('saveEstimate').disabled=true;const result=jobQuote(...values('jh','jr','jm','je','mar'));latestQuote={...result,inputs:Object.fromEntries(['jh','jr','jm','je','mar'].map(id=>[id,$(id).value]))};$('saveEstimate').disabled=false;return `${money(result.cost)} cost / ${money(result.quote)} quote / ${money(result.profit)} profit`;});
['jh','jr','jm','je','mar'].forEach(id=>$(id).addEventListener('input',()=>{latestQuote=null;$('saveEstimate').disabled=true;text('jobResult','Inputs changed. Build the quote again.');}));
calculate('hoursCalc','hoursResult',()=>{const result=labor(...values('workers','eachHours','hourRate'));return `${result.hours.toFixed(1)} man-hours / ${money(result.cost)}`;});
function message(role,content){const node=document.createElement('div');node.className=`message ${role}`;const label=document.createElement('strong');label.textContent=role==='user'?'You: ':'Savage AI: ';const body=document.createElement('span');body.dataset.noTranslate='';body.textContent=content;node.append(label,body);$('chatLog').append(node);$('chatLog').scrollTop=$('chatLog').scrollHeight;}
// Voice input and speech playback use opt-in browser services.
const Recognition=window.SpeechRecognition||window.webkitSpeechRecognition;
const synth=window.speechSynthesis;
const canSpeak=!!(synth&&window.SpeechSynthesisUtterance);
let recognition=null,readReplies=false,lastReply='';
try{readReplies=localStorage.getItem('savage-spoken-replies')==='true';}catch{}
const voiceBar=document.createElement('div');voiceBar.className='row';voiceBar.dataset.noTranslate='';
function voiceControl(){const b=document.createElement('button');b.type='button';b.className='btn';voiceBar.append(b);return b;}
const mic=voiceControl(),read=voiceControl(),replay=voiceControl(),stop=voiceControl();
const voicePicker=document.createElement('select');voicePicker.setAttribute('aria-label','Choose speaking voice');voicePicker.dataset.noTranslate='';voicePicker.style.maxWidth='100%';
const voiceLabel=document.createElement('label');voiceLabel.dataset.noTranslate='';voiceLabel.textContent='Speaking voice / Voz: ';voiceLabel.append(voicePicker);
let selectedVoice='';try{selectedVoice=localStorage.getItem('savage-voice')||'';}catch{}
function refreshVoices(){
 if(!canSpeak)return;
 const available=synth.getVoices().filter(v=>v.lang.toLowerCase().startsWith(voiceLang().slice(0,2).toLowerCase()));
 const prior=selectedVoice;voicePicker.replaceChildren();
 const automatic=document.createElement('option');automatic.value='';automatic.textContent=words('Automatic (best available)','Automática (mejor disponible)');voicePicker.append(automatic);
 for(const v of available){const option=document.createElement('option');option.value=v.voiceURI;option.textContent=v.name+' ('+v.lang+')';voicePicker.append(option);}
 voicePicker.value=available.some(v=>v.voiceURI===prior)?prior:'';
}
voicePicker.onchange=()=>{selectedVoice=voicePicker.value;try{localStorage.setItem('savage-voice',selectedVoice);}catch{}if(canSpeak)synth.cancel();};
if(canSpeak){synth.addEventListener?.('voiceschanged',refreshVoices);}
const voiceStatus=document.createElement('p');voiceStatus.dataset.noTranslate='';voiceStatus.setAttribute('role','status');
const voiceNote=document.createElement('small');voiceNote.dataset.noTranslate='';
$('chatForm').after(voiceBar,voiceLabel,voiceStatus,voiceNote);
const words=(en,es)=>document.documentElement.lang.startsWith('es')?es:en;
const voiceLang=()=>words('en-US','es-US');
function updateVoiceControls(){
 const ready=signedIn&&aiEnabled&&!busy;
 mic.disabled=!ready||!Recognition;mic.textContent=recognition?words('STOP LISTENING','DEJAR DE ESCUCHAR'):words('TAP TO TALK','TOCA PARA HABLAR');
 read.disabled=!ready||!canSpeak;read.textContent=readReplies?words('SPOKEN REPLIES: ON','RESPUESTAS POR VOZ: SÍ'):words('SPOKEN REPLIES: OFF','RESPUESTAS POR VOZ: NO');read.setAttribute('aria-pressed',String(readReplies));
 replay.disabled=!ready||!canSpeak||!lastReply||!!recognition;replay.textContent=words('READ LAST ANSWER','LEER RESPUESTA');
 voicePicker.disabled=!canSpeak;voiceLabel.hidden=!canSpeak;
 stop.disabled=!canSpeak;stop.textContent=words('STOP AUDIO','DETENER AUDIO');
 voiceNote.textContent=Recognition?words('Tap to talk sends recognized speech as text. Your browser may use an online speech service; Savage AI receives only the transcript.','Toca para hablar y enviar el texto reconocido. El navegador puede usar un servicio de voz en línea; Savage AI solo recibe la transcripción.'):words('Voice input is unavailable here. Use the keyboard microphone to dictate, then tap Find the Solution.','La entrada de voz no está disponible aquí. Usa el micrófono del teclado y toca Buscar solución.');
}
function stopVoice(){if(recognition){const active=recognition;recognition=null;try{active.abort();}catch{}}if(canSpeak)synth.cancel();updateVoiceControls();}
function speakReply(answer){
 if(!canSpeak||!signedIn||!aiEnabled||recognition)return;
 synth.cancel();const spoken=answer.replace(/[*#_~`]/g,'').trim();if(!spoken)return;
 const parts=spoken.match(/.{1,180}(?:\s|$)|\S{1,180}/gs)||[spoken];
 const voices=synth.getVoices().filter(v=>v.lang.toLowerCase().startsWith(voiceLang().slice(0,2).toLowerCase()));
 const chosen=voices.find(v=>v.voiceURI===selectedVoice)||voices.find(v=>/enhanced|premium|natural/i.test(v.name))||voices.find(v=>v.localService)||voices[0];
 for(const part of parts){if(!part.trim())continue;const u=new SpeechSynthesisUtterance(part);u.lang=voiceLang();if(chosen)u.voice=chosen;u.rate=0.97;u.pitch=1;u.onerror=e=>{if(!['canceled','interrupted'].includes(e.error))voiceStatus.textContent=words('Audio could not play. Tap Read last answer.','No se pudo reproducir. Toca Leer respuesta.');};synth.speak(u);}
}
mic.onclick=()=>{
 if(!signedIn||!aiEnabled||busy||!Recognition)return;
 if(recognition){try{recognition.stop();}catch{stopVoice();}return;}
 if(canSpeak){synth.cancel();readReplies=true;try{localStorage.setItem('savage-spoken-replies','true');}catch{}}
 const active=new Recognition();recognition=active;let transcript='',failed=false;
 active.lang=voiceLang();active.interimResults=false;active.continuous=false;active.maxAlternatives=1;
 active.onresult=e=>{if(recognition!==active)return;for(let i=e.resultIndex;i<e.results.length;i++)if(e.results[i].isFinal)transcript+=' '+e.results[i][0].transcript;};
 active.onerror=e=>{failed=true;if(recognition!==active)return;const denied=e.error==='not-allowed'||e.error==='service-not-allowed';const missing=e.error==='no-speech';voiceStatus.textContent=denied?words('Microphone access denied. Allow microphone access in browser settings, then try again.','Acceso al micrófono denegado. Activa el permiso en el navegador e inténtalo de nuevo.'):missing?words('No speech detected. Tap to try again.','No se detectó voz. Toca para intentar otra vez.'):words('Speech recognition failed. Check your connection or use keyboard dictation.','Falló el reconocimiento de voz. Revisa tu conexión o usa el dictado del teclado.');};
 active.onend=()=>{if(recognition!==active)return;recognition=null;updateVoiceControls();if(failed)return;const q=transcript.trim();if(!q){voiceStatus.textContent=words('No speech recognized. Tap to try again.','No se reconoció voz. Toca para intentar otra vez.');return;}if(!signedIn||!aiEnabled||busy)return;const field=$('problem');const draft=!!field.value.trim();field.value=(draft?field.value.trim()+' '+q:q).slice(0,4000);voiceStatus.textContent=draft?words('Review your question before sending.','Revisa tu pregunta antes de enviarla.'):'';if(!draft)$('chatForm').requestSubmit();};
 voiceStatus.textContent=words('Listening…','Escuchando…');updateVoiceControls();try{active.start();}catch{recognition=null;updateVoiceControls();voiceStatus.textContent=words('Microphone unavailable. Try keyboard dictation.','Micrófono no disponible. Usa el dictado del teclado.');}
};
read.onclick=()=>{readReplies=!readReplies;try{localStorage.setItem('savage-spoken-replies',String(readReplies));}catch{}if(canSpeak&&!readReplies)synth.cancel();updateVoiceControls();};
replay.onclick=()=>speakReply(lastReply);stop.onclick=()=>{if(canSpeak)synth.cancel();};
window.addEventListener('pagehide',stopVoice);
window.addEventListener('hashchange',()=>{if(location.hash&&location.hash!=='#home')stopVoice();});
onLanguageChange(()=>{stopVoice();voiceStatus.textContent='';refreshVoices();updateVoiceControls();});
refreshVoices();
updateVoiceControls();
$('chatForm').onsubmit=async event=>{
  event.preventDefault();if(busy || !aiEnabled || !signedIn)return;
  stopVoice();
  const content=$('problem').value.trim();if(!content){status('chatStatus','Enter your question first.',true);return;}
  // Keep recent complete exchanges; server applies its own stricter independent limits.
  const history=messages.slice(-10).map(m=>({...m,content:m.content.slice(0,4000)}));while(history.length && history.reduce((n,m)=>n+m.content.length,content.length)>16000)history.splice(0,2);
  const pending=[...history,{role:'user',content}];busy=true;updateChat();status('chatStatus','Thinking…');
  try{const result=await api('/api/chat',{messages:pending});message('user',content);message('assistant',result.answer);messages=[...pending,{role:'assistant',content:result.answer}];$('problem').value='';status('chatStatus','Answer ready.');lastReply=result.answer;if(readReplies&&(!location.hash||location.hash==='#home'))speakReply(result.answer);}
  catch(error){status('chatStatus',error.name==='TimeoutError'?'The request timed out. Your question is still here; try again.':error.message,true);}
  finally{busy=false;updateChat();}
};
$('newChat').onclick=()=>{stopVoice();lastReply='';updateVoiceControls();messages=[];$('chatLog').replaceChildren();$('problem').value='';status('chatStatus','New chat started.');$('problem').focus();};
$('pick').onchange=async event=>{
  const file=event.target.files?.[0];if(!file)return;
  if(!['image/jpeg','image/png','image/webp'].includes(file.type) || file.size>5*1024*1024){status('chatStatus','Choose a JPEG, PNG, or WebP image under 5 MB.',true);event.target.value='';return;}
  try{const bitmap=await createImageBitmap(file);if(bitmap.width*bitmap.height>20000000){bitmap.close();throw Error('Choose an image under 20 megapixels.');}bitmap.close();if(backgroundUrl)URL.revokeObjectURL(backgroundUrl);backgroundUrl=URL.createObjectURL(file);$('hero').style.backgroundImage=`url("${backgroundUrl}")`;status('chatStatus','Background updated for this visit.');}
  catch(error){status('chatStatus',error.message || 'Could not read that image.',true);}
};
$('reset').onclick=()=>{if(backgroundUrl)URL.revokeObjectURL(backgroundUrl);backgroundUrl=null;$('hero').style.backgroundImage='';$('pick').value='';status('chatStatus','Default background restored.');};
$('saveFeedback').onclick=async()=>{
  $('saveFeedback').disabled=true;$('feedbackResult').hidden=false;
  try{const result=await api('/api/feedback',{liked:$('like').value,fixes:$('bad').value,missing:$('missing').value});status('feedbackResult',`Feedback #${result.id} received. Thank you.`);['like','bad','missing'].forEach(id=>$(id).value='');}
  catch(error){status('feedbackResult',error.message,true);}finally{$('saveFeedback').disabled=false;}
};

const storageKey='savage-solutions-v1';let records={projects:[],estimates:[]}, storageReady=true;
function validateRecords(saved){
  const validText=(value,max)=>typeof value==='string' && value.length<=max;
  if(!saved || !Array.isArray(saved.projects) || !Array.isArray(saved.estimates) || saved.projects.length>200 || saved.estimates.length>200)throw Error('Invalid backup.');
  for(const item of [...saved.projects,...saved.estimates])if(!item || !validText(item.id,100) || !validText(item.name,120) || !validText(item.createdAt,100) || !Number.isFinite(Date.parse(item.createdAt)))throw Error('Invalid record.');
  for(const item of saved.projects)if(!validText(item.notes,2000) || typeof item.done!=='boolean')throw Error('Invalid project.');
  for(const item of saved.estimates)if(![item.cost,item.quote,item.profit].every(n=>typeof n==='number' && Number.isFinite(n) && n>=0))throw Error('Invalid estimate.');
  return saved;
}
try{const saved=JSON.parse(localStorage.getItem(storageKey) || 'null');if(saved)records=validateRecords(saved);}
catch{storageReady=false;status('projectStatus','Saved browser data could not be read. Export your data for recovery before clearing this site’s storage. New saves are blocked to protect existing data.',true);}
function persist(next){if(!storageReady){status('projectStatus','Existing data could not be read. Export it for recovery before clearing site storage.',true);return false;}try{localStorage.setItem(storageKey,JSON.stringify(next));records=next;renderRecords();return true;}catch{status('projectStatus','Browser storage is unavailable or full. Your changes were not saved.',true);return false;}}
function recordCard(item,type){
  const card=document.createElement('article');card.className='record';const title=document.createElement('h3');title.dataset.noTranslate='';title.textContent=item.name || 'Untitled';card.append(title);
  const details=document.createElement('p');if(type==='projects'){const notes=document.createElement('span');notes.dataset.noTranslate='';notes.textContent=item.notes||'';const state=document.createElement('span');state.textContent='\n'+localize('Status: '+(item.done?'Complete':'In progress'));details.append(notes,state);}else{details.textContent=`${money(item.cost)} cost / ${money(item.quote)} quote / ${money(item.profit)} profit\nSaved ${new Date(item.createdAt).toLocaleDateString()}`;}card.append(details);
  if(type==='projects'){
    const edit=document.createElement('button');edit.className='btn';edit.textContent='EDIT';edit.setAttribute('aria-label',`Edit ${item.name}`);edit.onclick=()=>{const name=prompt('Project name:',item.name);if(!name?.trim())return;const notes=prompt('Project notes:',item.notes);if(notes===null)return;persist({...records,projects:records.projects.map(p=>p.id===item.id?{...p,name:name.trim().slice(0,120),notes:notes.slice(0,2000)}:p)});};card.append(edit);
    const toggle=document.createElement('button');toggle.className='btn';toggle.textContent=item.done?'REOPEN':'MARK COMPLETE';toggle.onclick=()=>persist({...records,projects:records.projects.map(p=>p.id===item.id?{...p,done:!p.done}:p)});card.append(toggle);
  }
  const remove=document.createElement('button');remove.className='btn';remove.textContent='DELETE';remove.setAttribute('aria-label',`Delete ${item.name}`);remove.onclick=()=>{if(confirm(`Delete ${item.name}?`))persist({...records,[type]:records[type].filter(p=>p.id!==item.id)});};card.append(remove);return card;
}
function renderRecords(){for(const [type,id] of [['projects','projectList'],['estimates','estimateList']]){const nodes=records[type].map(item=>recordCard(item,type));if(!nodes.length){const empty=document.createElement('p');empty.textContent=`No saved ${type} yet.`;nodes.push(empty);}$(id).replaceChildren(...nodes);}}
$('projectForm').onsubmit=event=>{event.preventDefault();const name=$('projectName').value.trim();if(!name)return status('projectStatus','Enter a project name.',true);if(records.projects.length>=200)return status('projectStatus','Export and remove older projects before adding more.',true);const project={id:crypto.randomUUID(),name,notes:$('projectNotes').value.trim(),done:false,createdAt:new Date().toISOString()};if(persist({...records,projects:[...records.projects,project]})){$('projectForm').reset();status('projectStatus','Project saved in this browser.');}};
$('saveEstimate').onclick=()=>{if(!latestQuote)return;if(records.estimates.length>=200){location.hash='projects';return status('projectStatus','Export and remove older estimates before adding more.',true);}const name=prompt('Name this estimate:','Job estimate');if(!name?.trim())return;if(persist({...records,estimates:[...records.estimates,{id:crypto.randomUUID(),name:name.trim().slice(0,120),...latestQuote,createdAt:new Date().toISOString()}]})){location.hash='projects';status('projectStatus','Estimate saved in this browser.');}else location.hash='projects';};
$('exportData').onclick=()=>{let content;try{content=storageReady?JSON.stringify(records,null,2):localStorage.getItem(storageKey);if(!content)throw Error();}catch{return status('projectStatus','Browser storage cannot be accessed for export.',true);}const url=URL.createObjectURL(new Blob([content],{type:'application/json'}));const link=document.createElement('a');link.href=url;link.download='savage-solutions-backup.json';link.click();setTimeout(()=>URL.revokeObjectURL(url),1000);};
window.addEventListener('storage',event=>{if(event.key!==storageKey)return;try{records=event.newValue?validateRecords(JSON.parse(event.newValue)):{projects:[],estimates:[]};storageReady=true;renderRecords();status('projectStatus','Saved records updated in another tab.');}catch{storageReady=false;status('projectStatus','Another tab wrote unreadable data. Saves are blocked; export a recovery copy.',true);}});
onLanguageChange(()=>{renderTradeTools();renderRecords();for(const node of $('chatLog').querySelectorAll('.message strong'))node.textContent=node.parentElement.classList.contains('user')?'You: ':'Savage AI: ';});
renderRecords();session();

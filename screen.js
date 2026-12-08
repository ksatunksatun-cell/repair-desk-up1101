const photo=false;
const $=s=>document.querySelector(s), form=$('#intake'), state=$('#state');
let engine,mode,lookup;
const texts={accepted:'Принят',working:'В работе',done:'Завершён',cancelled:'Отменён'};
async function file(path){const r=await fetch(path);if(!r.ok)throw Error(path);return r.text()}
const statements=new Map();
async function call(name,data={}){
 if(mode==='server'){const r=await fetch('/rpc/'+name,{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify(data)});const result=await r.json();if(!r.ok)throw Error(result.error);return result.value}
 if(!statements.has(name))statements.set(name,await file('actions/'+name+'.sql'));
 const sql=statements.get(name);return (await engine.query(sql,sql.includes('$1')?[JSON.stringify(data)]:[])).rows[0].result;
}
function options(sel,rows){for(const [id,title] of rows)sel.add(new Option(title,id))}
function node(t,s){const e=document.createElement(t);e.textContent=s;return e}
async function refresh(){const rows=await call('queue',{search:$('#search').elements.search.value});const grid=$('#rows');grid.replaceChildren();
 for(const r of rows){const a=node('article','');a.append(node('strong','#'+r.id+' · '+r.model),node('span',r.client+' / '+r.master),node('small',texts[r.status]+' · '+r.total+' ₽'));if(photo)a.append(node('small',[r.kit,r.symptom,r.finding].filter(Boolean).join(' · ')));
 async function change(name,data){const value=await call(name,{id:r.id,...data});if(value==null)throw Error('Карточка уже изменилась. Обнови журнал.');await refresh();state.textContent='Изменения сохранены.'}
 function button(label,fn){const b=node('button',label);b.onclick=async()=>{b.disabled=true;try{await fn()}catch(e){state.textContent=e.message}finally{b.disabled=false}};a.append(b)}
 if(['accepted','working'].includes(r.status)){
 if(photo&&r.status==='working'){const finding=node('input','');finding.placeholder='Результат диагностики';finding.value=r.finding||'';a.append(finding);for(const qc of [false,true])button(qc?'Контроль пройден · выдать':'Записать диагноз',()=>{if(!finding.value.trim())throw Error('Введи результат диагностики');return change('advance',{finding:finding.value,qc})})}
 else {button(r.status==='accepted'?'Взять в работу':'Завершить',()=>change(photo?'start':'advance',{before:r.status}));if(!photo){const sel=node('select','');sel.setAttribute('aria-label','Дополнительная услуга');options(sel,lookup.services);a.append(sel);button('Добавить услугу',()=>change('add',{service:+sel.value,qty:1}))}}}
 grid.append(a)}if(!rows.length)grid.append(node('p','Заказы не найдены.'))}
async function init(){mode=JSON.parse(await file('mode.json')).mode;
 if(mode==='browser'){const {PGlite}=await import('./vendor/index.js');engine=new PGlite();await engine.waitReady;for(const f of ['02_schema','03_seed','07_indexes'])await engine.exec(await file('sql/'+f+'.sql'))}
 lookup=await call('catalog');options(form.device,lookup[photo?'gear':'devices']);options(form.master,lookup[photo?'technicians':'staff']);options(form.service,lookup[photo?'tariffs':'services']);await refresh();form.querySelector('button').disabled=false;state.textContent=mode==='server'?'Рабочая база · данные сохраняются':'Браузерная демонстрация · обновление страницы сбрасывает изменения'}
form.onsubmit=async e=>{e.preventDefault();const btn=form.querySelector('button');btn.disabled=true;try{const data=Object.fromEntries(new FormData(form));data.due=data.due||null;const id=await call('create',data);$('#search').reset();await refresh();state.textContent='Оформлен заказ № '+id}catch(e){state.textContent=e.message}finally{btn.disabled=false}};
$('#search').onsubmit=e=>{e.preventDefault();refresh().catch(e=>state.textContent=e.message)};
init().catch(e=>state.textContent='Ошибка запуска: '+e.message);

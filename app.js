const $=id=>document.getElementById(id);
const tables={orders:['Заказы','order_id'],clients:['Клиенты','client_id'],devices:['Устройства','device_id'],staff:['Сотрудники','staff_id'],services:['Услуги','service_id'],order_items:['Позиции заказов','order_id, service_id']};
const titles=['Активные за ноябрь','Поиск устройства','Заказы и исполнители','Число заказов клиента','Стоимость заказов','Завершения по мастерам','Заказы выше средней стоимости','Просроченные заказы','Популярные услуги','Сводка за месяц'];
const first=`SELECT o.order_id AS "Заказ", c.full_name AS "Клиент",
       d.model AS "Устройство", s.full_name AS "Мастер"
FROM orders o JOIN devices d USING (device_id)
JOIN clients c USING (client_id) JOIN staff s USING (staff_id)
ORDER BY o.order_id LIMIT 12;`;
const presets=new Map([['cards',first]]), buttons=new Map();
let busy=true,ready=false,currentPage=0;
$('editor').value=first;
const worker=new Worker(new URL('./engine.js',import.meta.url),{type:'module'});
function el(tag,txt){const node=document.createElement(tag);node.textContent=txt;return node}
function setBusy(next){
 busy=next;
 $('run').disabled=busy||!ready;$('presets').disabled=busy||!ready;$('editor').disabled=!ready;
 for(const b of buttons.values())b.disabled=busy||!ready;
}
function message(txt,error=false){const p=el('p',txt);p.className='msg'+(error?' error':'');$('grid').replaceChildren(p);$('pager').hidden=true;$('count').textContent=''}
function fail(txt){ready=false;setBusy(false);message(txt,true);const b=el('button','Попробовать снова');b.className='retry';b.onclick=()=>location.reload();$('grid').append(b)}
function run(){if(!ready||busy)return;const sql=$('editor').value.trim();if(!sql)return;setBusy(true);message('Выполняем запрос…');worker.postMessage({type:'run',sql})}
for(const [name,[label,key]] of Object.entries(tables)){
 const btn=el('button','');btn.append(el('span',label),el('small',''));btn.disabled=true;buttons.set(name,btn);$('tables').append(btn);
 btn.onclick=()=>{for(const other of buttons.values())other.classList.toggle('active',other===btn);$('presets').value='custom';$('editor').value='SELECT * FROM repair.'+name+'\nORDER BY '+key+';';run()};
}
function setCounts(counts){for(const [k,n] of Object.entries(counts))buttons.get(k).lastChild.textContent=n===null?'—':n.toLocaleString('ru-RU')}
function result(d){
 currentPage=d.page;const fmt=x=>x.toLocaleString('ru-RU');
 $('count').textContent=d.fields.length?'Строк: '+fmt(d.total):'';
 $('grid').replaceChildren();$('grid').scrollTop=0;
 if(d.fields.length){
  const table=el('table',''),head=table.createTHead().insertRow();
  for(const name of d.fields){const th=el('th',name);th.scope='col';head.append(th)}
  const body=table.createTBody();for(const row of d.rows){const tr=body.insertRow();for(const value of row){const cell=tr.insertCell();cell.textContent=value===null?'NULL':typeof value==='object'?JSON.stringify(value):String(value)}}
  $('grid').append(table);if(!d.total)$('grid').append(el('p','Запрос выполнен. Подходящих строк нет.'));
 }else message('Команда выполнена.');
 $('pager').hidden=d.pages<2;$('page').textContent=(d.page+1)+' / '+fmt(d.pages);$('prev').disabled=!d.page;$('next').disabled=d.page+1>=d.pages;setBusy(false);
}
worker.onerror=()=>fail('Не удалось запустить PostgreSQL. Обнови страницу в современном браузере.');
worker.onmessage=({data:d})=>{if(d.type==='ready'){ready=true;setCounts(d.counts);setBusy(false);run()}else if(d.type==='result')result(d);else if(d.type==='counts')setCounts(d.counts);else if(d.type==='fatal')fail(d.message);else{message(d.message,true);setBusy(false)}};
$('prev').onclick=()=>worker.postMessage({type:'page',page:currentPage-1});$('next').onclick=()=>worker.postMessage({type:'page',page:currentPage+1});
$('run').onclick=run;$('editor').onkeydown=e=>{if((e.ctrlKey||e.metaKey)&&e.key==='Enter'){e.preventDefault();run()}};
function clearTable(){for(const b of buttons.values())b.classList.remove('active')}
$('editor').oninput=()=>{$('presets').value='custom';clearTable()};
$('presets').onchange=()=>{clearTable();const v=presets.get($('presets').value);if(v){$('editor').value=v;run()}else $('editor').focus()};
async function init(){
 const res=await fetch('./assets/queries.json');if(!res.ok)throw Error('Список запросов не загрузился.');
 const samples=await res.json();$('presets').replaceChildren(new Option('Карточки заказов','cards'));
 for(const [i,s] of samples.entries()){presets.set(s.id,s.sql);$('presets').add(new Option(s.id+' · '+titles[i],s.id))}
 $('presets').add(new Option('Свой SQL','custom'));worker.postMessage({type:'start'});
}
init().catch(e=>fail(e.message));

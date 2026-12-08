import {PGlite} from './vendor/index.js';
const db=new PGlite({parsers:{1082:v=>v,1114:v=>v,1184:v=>v}});
const tables=['orders','clients','devices','staff','services','order_items'];
let results=[],fields=[];
const size=30;
async function counts(){
 const answer={};
 for(const name of tables){
  try{const r=await db.query('SELECT count(*) AS n FROM repair.'+name);answer[name]=Number(r.rows[0].n)}catch{answer[name]=null}
 }
 return answer;
}
function page(n){
 const pages=Math.max(1,Math.ceil(results.length/size));
 n=Math.max(0,Math.min(n,pages-1));
 postMessage({type:'result',fields,rows:results.slice(n*size,(n+1)*size),total:results.length,page:n,pages,size});
}
async function boot(){
 await db.waitReady;
 for(const f of ['02_schema','03_seed','06_benchmark_data','07_indexes']){
  if(f==='06_benchmark_data')await db.exec("SELECT setval('repair.orders_order_id_seq',51)");
  const r=await fetch('./assets/'+f+'.sql');
  if(!r.ok)throw Error('Не удалось прочитать файл '+f);
  await db.exec(await r.text());
 }
 await db.exec('SET search_path=repair,public');
 postMessage({type:'ready',counts:await counts()});
}
self.onmessage=async({data})=>{
 try{
  if(data.type==='start'){await boot();return}
  if(data.type==='page'){page(data.page);return}
  const out=await db.exec(data.sql,{rowMode:'array'});
  const last=out.at(-1);
  fields=last?.fields.map(f=>f.name)??[];results=last?.rows??[];
  page(0);
  postMessage({type:'counts',counts:await counts(),affected:last?.affectedRows??0});
 }catch(e){postMessage({type:data.type==='start'?'fatal':'error',message:e.message})}
};

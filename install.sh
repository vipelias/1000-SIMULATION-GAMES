#!/data/data/com.termux/files/usr/bin/bash

set -e
mkdir -p css js games img

cat <<'HTML' > index.html
<!DOCTYPE html>
<html lang="es">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<meta name="theme-color" content="#10101c">
<title>SIMULATION1000</title>
<link rel="stylesheet" href="css/style.css">
</head>
<body>
<header>
  <div class="logo">🎮 SIMULATION<span>1000</span></div>
  <button id="avatarButton">👤</button>
</header>

<section class="hero">
  <span class="tag">100% OFFLINE</span>
  <h1>1000 juegos.<br><span>Infinitas experiencias.</span></h1>
  <p>Simulación y diversión satisfactoria.</p>
  <input id="search" placeholder="🔎 Buscar juegos...">
</section>

<section class="profile">
  <div id="avatar" class="avatar">😎</div>
  <div>
    <h3>Mi jugador</h3>
    <p>Nivel <b id="level">1</b> · 🪙 <b id="coins">0</b></p>
    <small id="xp">0 XP</small>
  </div>
</section>

<main>
<h2>Explorar juegos</h2>
<nav id="categories"></nav>
<div class="toolbar">
<button id="allBtn">🎮 Todos</button>
<button id="favBtn">❤️ Favoritos</button>
</div>
<div id="gameGrid" class="game-grid"></div>
</main>

<div id="gameScreen" class="game-screen hidden">
  <header>
    <button id="backButton">⬅ VOLVER</button>
    <b id="gameTitle">Juego</b>
    <button id="pauseButton">Ⅱ</button>
  </header>
  <div id="gameArea"></div>
</div>

<footer>SIMULATION1000 · OFFLINE GAMING</footer>

<script src="js/storage.js"></script>
<script src="js/games.js"></script>
<script src="js/avatar.js"></script>
<script src="js/engine.js"></script>
<script src="js/app.js"></script>
</body>
</html>
HTML

cat <<'CSS' > css/style.css
*{box-sizing:border-box}
body{margin:0;background:#10101c;color:white;font-family:Arial,sans-serif}
header{display:flex;justify-content:space-between;align-items:center;padding:17px;background:#191927;gap:10px}
.logo{font-size:17px;font-weight:bold}
.logo span,.hero h1 span{color:#a58aff}
button{border:0;border-radius:11px;padding:11px 14px;background:#7655dc;color:white;font-weight:bold;cursor:pointer}
button:active{transform:scale(.96)}
.hero{padding:35px 22px;background:linear-gradient(145deg,#33245d,#17172b)}
.tag{background:#40346a;color:#c3adff;padding:7px 12px;border-radius:20px;font-size:11px}
.hero h1{font-size:32px;line-height:1.2}
.hero p,.profile p{color:#c5c1d6}
#search{width:100%;padding:15px;border-radius:12px;background:#171727;border:1px solid #484064;color:white;margin-top:15px}
.profile{margin:18px;padding:17px;background:#1d1d30;border-radius:16px;display:flex;align-items:center;gap:15px}
.avatar{width:58px;height:58px;display:grid;place-items:center;background:#373052;border-radius:50%;font-size:32px}
.profile p{margin:5px 0}
main{padding:10px 18px 30px}
#categories,.toolbar{display:flex;gap:8px;overflow-x:auto;padding:12px 0}
#categories button{white-space:nowrap;background:#292940}
#categories button.active{background:#7655dc}
.game-grid{display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:12px}
.game-card{background:#202035;border:1px solid #34344c;border-radius:14px;overflow:hidden}
.game-cover{height:110px;display:grid;place-items:center;font-size:48px;background:linear-gradient(140deg,#38305b,#24243c)}
.game-info{padding:11px}
.game-info h3{font-size:14px;margin:3px 0 7px}
.game-info p{font-size:11px;color:#aaa5c2;min-height:27px}
.game-actions{display:flex;gap:5px}
.game-actions button{flex:1;padding:9px 5px;font-size:11px}
.favorite{background:#39334c}
footer{text-align:center;padding:25px;color:#77758f;font-size:12px}
.game-screen{position:fixed;inset:0;background:#10101c;z-index:10;overflow:auto}
.hidden{display:none!important}
#gameArea{padding:20px;text-align:center}
#gameArea canvas{max-width:100%;touch-action:none;background:#202035;border-radius:15px}
.game-controls{display:flex;justify-content:center;gap:10px;flex-wrap:wrap;margin:18px}
.game-object{font-size:55px;padding:20px;cursor:pointer}
.tube-row{display:flex;justify-content:center;gap:10px;flex-wrap:wrap;margin:40px 0}
.tube{width:48px;height:140px;border:3px solid #aaa;border-top:0;border-radius:0 0 15px 15px;display:flex;flex-direction:column-reverse;overflow:hidden}
.liquid{height:25%;width:100%}
@media(min-width:650px){.game-grid{grid-template-columns:repeat(4,1fr)}main{max-width:1100px;margin:auto}}
CSS

cat <<'JS' > js/storage.js
const Storage={
 defaults:{coins:0,xp:0,level:1,favorites:[],played:[],scores:{}},
 get(){
  try{return {...this.defaults,...JSON.parse(localStorage.getItem("sim1000")||"{}")}}
  catch(e){return {...this.defaults}}
 },
 save(d){localStorage.setItem("sim1000",JSON.stringify(d))},
 reward(id){
  const d=this.get();d.coins+=5;d.xp+=10;
  d.played=[...new Set([...d.played,id])];
  d.level=Math.floor(d.xp/100)+1;this.save(d);return d
 },
 favorite(id){
  const d=this.get();
  d.favorites=d.favorites.includes(id)?d.favorites.filter(x=>x!==id):[...d.favorites,id];
  this.save(d);return d
 }
};
JS

cat <<'JS' > js/games.js
const categories=[
"Simulación","Satisfactorios","Construcción","Física",
"Limpieza","Creativos","Vehículos","Naturaleza"
];
const templates=[
["Liquid Sort","🧪","Ordena líquidos de colores.","Satisfactorios"],
["Mini Factory","🏭","Administra una fábrica.","Simulación"],
["Block Builder","🧱","Construye estructuras.","Construcción"],
["Color Splash","🎨","Mezcla colores.","Creativos"],
["Water Flow","💧","Experimenta con agua.","Física"],
["Soap Master","🧼","Limpia objetos.","Limpieza"],
["Car Mechanic","🚗","Repara vehículos.","Vehículos"],
["Tiny Farm","🌾","Cuida tu granja.","Naturaleza"],
["Bubble Pop","🫧","Revienta burbujas.","Satisfactorios"],
["Sand World","🏖️","Moldea montañas de arena.","Física"],
["Wood Cutter","🪵","Corta madera.","Satisfactorios"],
["Garden Life","🌻","Diseña tu jardín.","Naturaleza"],
["City Builder","🏙️","Construye una ciudad.","Construcción"],
["Pixel Painter","🖌️","Pinta píxeles.","Creativos"],
["Clean House","🧽","Limpia habitaciones.","Limpieza"],
["Traffic Master","🚦","Controla el tráfico.","Vehículos"]
];
const games=Array.from({length:1000},(_,i)=>{
 const t=templates[i%templates.length];
 const batch=Math.floor(i/templates.length)+1;
 return {id:i+1,name:batch===1?t[0]:t[0]+" "+batch,emoji:t[1],
 description:t[2],category:t[3],type:(i%5)};
});
JS

cat <<'JS' > js/avatar.js
const Avatar={
 faces:["😎","🤖","👽","🥷","🦊","🐱","🐸","👻","🦁","🐼","🐵","🤑"],
 index:0,
 init(){
  this.index=Number(localStorage.getItem("simAvatar")||0);
  this.render();
  document.getElementById("avatarButton").onclick=()=>{
   this.index=(this.index+1)%this.faces.length;
   localStorage.setItem("simAvatar",this.index);this.render()
  };
 },
 render(){document.getElementById("avatar").textContent=this.faces[this.index]}
};
JS

cat <<'JS' > js/engine.js
const Engine={
 current:null,paused:false,interval:null,score:0,
 open(game){
  this.stop();this.current=game;this.score=0;this.paused=false;
  document.getElementById("gameTitle").textContent=game.name;
  document.getElementById("gameScreen").classList.remove("hidden");
  this.startGame(game);
 },
 stop(){
  if(this.interval)clearInterval(this.interval);
  this.interval=null;
 },
 startGame(game){
  const area=document.getElementById("gameArea");
  area.innerHTML="";
  const title=document.createElement("h2");
  title.textContent=game.name;area.append(title);
  const desc=document.createElement("p");
  desc.textContent=game.description;area.append(desc);
  if(game.id===1){this.liquid(area);return}
  if(game.id%4===0){this.clicker(area);return}
  if(game.id%4===1){this.target(area);return}
  if(game.id%4===2){this.memory(area);return}
  this.collect(area);
 },
 finish(){
  this.stop();
  if(!this.current)return;
  const d=Storage.reward(this.current.id);
  App.updateProfile();
  document.getElementById("gameArea").innerHTML=
   `<h2>🎉 ¡Partida terminada!</h2><p>Ganaste 5 monedas y 10 XP.</p><h3>⭐ Puntuación: ${this.score}</h3><button onclick="Engine.startGame(Engine.current)">Jugar otra vez</button>`;
 },
 clicker(area){
  let n=0;
  area.innerHTML+=`<h2 id="count">0</h2><div class="game-object" id="click">🫧</div><p>Toca tantas veces como puedas.</p><button id="done">Terminar</button>`;
  area.querySelector("#click").onclick=()=>{n++;this.score=n;area.querySelector("#count").textContent=n};
  area.querySelector("#done").onclick=()=>this.finish();
 },
 target(area){
  let n=0;
  area.innerHTML+=`<h2 id="count">0 / 10</h2><div class="game-object" id="target">🎯</div><p>Toca el objetivo 10 veces.</p>`;
  const target=area.querySelector("#target");
  target.onclick=()=>{
   n++;this.score=n;area.querySelector("#count").textContent=n+" / 10";
   if(n>=10)this.finish();
   else target.textContent=["⭐","💎","🎈","🟣"][n%4];
  };
 },
 memory(area){
  let seq=[],chosen=[],started=false;
  const colors=["🟥","🟦","🟩","🟨"];
  area.innerHTML+=`<h3>Memoriza la secuencia</h3><h2 id="sequence">❔ ❔ ❔</h2><div class="game-controls" id="choices"></div><p id="status">Pulsa comenzar.</p><button id="begin">Comenzar</button>`;
  const choices=area.querySelector("#choices");
  colors.forEach(c=>{const b=document.createElement("button");b.textContent=c;b.onclick=()=>{
   if(!started)return;chosen.push(c);
   if(chosen.length===seq.length){
    if(chosen.every((x,i)=>x===seq[i])){this.score+=10;area.querySelector("#status").textContent="¡Correcto!";area.querySelector("#begin").textContent="Siguiente";started=false}
    else{area.querySelector("#status").textContent="Inténtalo de nuevo";chosen=[]}
   }
  };choices.append(b)});
  area.querySelector("#begin").onclick=()=>{
   if(started)return;seq=Array.from({length:3},()=>colors[Math.floor(Math.random()*4)]);
   chosen=[];started=true;area.querySelector("#sequence").textContent=seq.join(" ");
   area.querySelector("#status").textContent="Observa y repite";setTimeout(()=>area.querySelector("#sequence").textContent="❔ ❔ ❔",1600)
  };
 },
 collect(area){
  let n=0;
  area.innerHTML+=`<h2 id="count">0 / 20</h2><div id="objects" class="game-controls"></div><p>Toca los objetos para recogerlos.</p>`;
  const objects=area.querySelector("#objects");
  for(let i=0;i<20;i++){
   const b=document.createElement("button");b.textContent=["💎","⭐","🪙","🍀"][i%4];
   b.onclick=()=>{if(b.disabled)return;b.disabled=true;b.style.opacity=".2";n++;this.score=n;area.querySelector("#count").textContent=n+" / 20";if(n===20)this.finish()};
   objects.append(b);
  }
 },
 liquid(area){
  const colors=["#ff4b67","#35b9ff","#ffd447","#a46bff"];
  let tubes=[],selected=null;
  const liquids=colors.flatMap(c=>Array(4).fill(c));
  for(let i=liquids.length-1;i>0;i--){let j=Math.floor(Math.random()*(i+1));[liquids[i],liquids[j]]=[liquids[j],liquids[i]]}
  tubes=[liquids.slice(0,4),liquids.slice(4,8),liquids.slice(8,12),liquids.slice(12,16),[],[]];
  area.innerHTML+=`<p>Ordena los cuatro colores en tubos separados.</p><div class="tube-row" id="tubes"></div><button id="restart">Reiniciar</button>`;
  const draw=()=>{
   const row=area.querySelector("#tubes");row.innerHTML="";
   tubes.forEach((tube,i)=>{
    const el=document.createElement("div");el.className="tube";
    tube.forEach(c=>{const l=document.createElement("div");l.className="liquid";l.style.background=c;el.append(l)});
    el.onclick=()=>{
     if(selected===null){if(tube.length)selected=i}
     else if(selected===i)selected=null;
     else{
      const from=tubes[selected],to=tubes[i],c=from.at(-1);
      if(from.length&&to.length<4&&(!to.length||to.at(-1)===c)){to.push(from.pop());this.score++}
      selected=null;
     }
     if(tubes.every(t=>!t.length||(t.length===4&&t.every(c=>c===t[0]))))this.finish();
     else draw();
    };
    if(selected===i)el.style.borderColor="#b69aff";
    row.append(el);
   });
  };
  area.querySelector("#restart").onclick=()=>this.startGame(this.current);
  draw();
 }
};
document.getElementById("backButton").onclick=()=>{
 Engine.stop();document.getElementById("gameScreen").classList.add("hidden")
};
document.getElementById("pauseButton").onclick=()=>{
 Engine.paused=!Engine.paused;
 document.getElementById("pauseButton").textContent=Engine.paused?"▶":"Ⅱ";
};
JS

cat <<'JS' > js/app.js
const App={
 category:"Todos",favoritesOnly:false,
 init(){
  Avatar.init();this.updateProfile();this.categories();this.render();
  document.getElementById("search").oninput=()=>this.render();
  document.getElementById("allBtn").onclick=()=>{this.favoritesOnly=false;this.render()};
  document.getElementById("favBtn").onclick=()=>{this.favoritesOnly=true;this.render()};
 },
 updateProfile(){
  const d=Storage.get();
  document.getElementById("coins").textContent=d.coins;
  document.getElementById("level").textContent=d.level;
  document.getElementById("xp").textContent=d.xp+" XP";
 },
 categories(){
  const nav=document.getElementById("categories");
  ["Todos",...categories].forEach(c=>{
   const b=document.createElement("button");b.textContent=c;
   if(c==="Todos")b.classList.add("active");
   b.onclick=()=>{this.category=c;nav.querySelectorAll("button").forEach(x=>x.classList.remove("active"));b.classList.add("active");this.render()};
   nav.append(b);
  });
 },
 render(){
  const grid=document.getElementById("gameGrid"),d=Storage.get();
  const q=document.getElementById("search").value.toLowerCase();
  const filtered=games.filter(g=>
   (this.category==="Todos"||g.category===this.category)&&
   (!this.favoritesOnly||d.favorites.includes(g.id))&&
   (g.name.toLowerCase().includes(q)||g.description.toLowerCase().includes(q))
  );
  grid.innerHTML="";
  filtered.slice(0,100).forEach(g=>{
   const card=document.createElement("article");card.className="game-card";
   card.innerHTML=`<div class="game-cover">${g.emoji}</div><div class="game-info"><h3>${g.id}. ${g.name}</h3><p>${g.description}</p><div class="game-actions"><button class="play">▶ JUGAR</button><button class="favorite">${d.favorites.includes(g.id)?"❤️":"🤍"}</button></div></div>`;
   card.querySelector(".play").onclick=()=>Engine.open(g);
   card.querySelector(".favorite").onclick=()=>{Storage.favorite(g.id);this.render()};
   grid.append(card);
  });
  const old=document.getElementById("resultCount");if(old)old.remove();
  const count=document.createElement("p");count.id="resultCount";count.textContent=`Mostrando ${Math.min(filtered.length,100)} de ${filtered.length} juegos`;grid.before(count);
 }
};
document.addEventListener("DOMContentLoaded",()=>App.init());
JS

cat <<'README' > README.md
# SIMULATION1000

Colección offline de minijuegos de simulación y experiencias satisfactorias.

## Ejecutar
Abre index.html en un navegador compatible o empaqueta el proyecto como aplicación Android.

## Características
- Catálogo generado de 1000 entradas.
- Ocho categorías.
- Juegos internos.
- Avatar, monedas, niveles y favoritos.
- Guardado local.
README

echo "===================================="
echo " SIMULATION1000 INSTALADO"
echo "===================================="
echo "Archivos creados correctamente."

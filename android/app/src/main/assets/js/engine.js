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

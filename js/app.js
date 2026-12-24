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

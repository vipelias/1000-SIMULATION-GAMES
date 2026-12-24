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

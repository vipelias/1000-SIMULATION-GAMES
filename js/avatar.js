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

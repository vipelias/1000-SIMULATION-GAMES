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

extends RefCounted
## Catálogo del campo de tiro. Los tiempos se expresan en pasos de 1/60 s.
## Datos provisionales para probar funciones antes de integrarlas en la campaña.
const NOMBRES=["Voluntario","Exploradora","Cazador","Soldado","Francotiradora","Comando"]
const ARMAS=["Pistola","Rifle","Escopeta","Fusil de asalto","Rifle de precisión","Lanzagranadas"]
const ROLES=["Primera línea","Interceptación","Corta distancia","Fuego sostenido","Antiblindaje","Demolición"]
const GUIA=["Ataca al más cercano con tiros individuales.","Busca al corredor antes de que alcance la línea.","Reparte cinco postas entre los infectados cercanos.","Encadena tres disparos y cambia de blanco si cae el primero.","Selecciona al blindado e ignora su coraza.","Lanza una granada al grupo más numeroso."]
const TONOS=[Color("ff9070"),Color("79f2ba"),Color("ffb454"),Color("ede578"),Color("72dcff"),Color("ff6a64")]
const DANOS=[6,24,7,9,65,32]
const PASOS=[41,42,62,36,95,96]
const CARGADOR=[6,5,3,9,3,2]
const RECARGA=[66,73,86,75,92,107]
const RAPIDEZ=[46,78,56,70,128,26]
const RADIO=210.
const TIPO=["Caminante","Corredor","Blindado"]
const VIDA=[18,24,60]
const AVANCE=[.51,1.34,.38]

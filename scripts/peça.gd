extends TileMapLayer

#Peces bàsiques del tetris desades com a vectors de coordenades enteres
#(0,0) és el pivot
const i : Array[Vector2i] = [Vector2i(0,0), Vector2i(-1,0), Vector2i(-2,0), Vector2i(1,0)]
const zeta : Array[Vector2i] = [Vector2i(0,0), Vector2i(-1,0), Vector2i(0,1), Vector2i(1,1)]
const essa : Array[Vector2i] = [Vector2i(0,0), Vector2i(1,0), Vector2i(0,1), Vector2i(-1,1)]
const O : Array[Vector2i] = [Vector2i(0,0), Vector2i(-1,0), Vector2i(0,1), Vector2i(-1,1)]
const jota : Array[Vector2i] = [Vector2i(0,0), Vector2i(-1,0), Vector2i(1,0), Vector2i(1,1)]
const ela : Array[Vector2i] = [Vector2i(0,0), Vector2i(-1,0), Vector2i(-1,1), Vector2i(1,0)]
const te : Array[Vector2i] = [Vector2i(0,0), Vector2i(-1,0), Vector2i(1,0), Vector2i(0,1)]

var peces := [i, zeta, essa, O, jota, ela, te]

# Renderitza la peça
func dibuixa_peça(peça: Array[Vector2i], posicio: Vector2i, atlas: int):
	for p in peça:
		set_cell(posicio + p, 0, Vector2i(atlas,0))

func esborra_peça(peça: Array[Vector2i], posicio: Vector2i):
	for p in peça:
		erase_cell(posicio + p)

# Tria una peça a l'atzar, diferent de la peça existent
func tria_atzar(actual: int = -1) -> int:
	while true:
		var r = randi_range(0, peces.size() - 1)
		if r != actual:
			return r
	return 0

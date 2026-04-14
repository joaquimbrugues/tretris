extends Node2D
@onready var capa_peça: TileMapLayer = $Capes/Peça
@onready var hud: Control = $HUD

@export var COLS: int = 10
@export var ROWS: int = 20
const CASELLA_PROPERA: Vector2i = Vector2i(16, 6)

var tipus_peça_actual: int
const pos_inicial: Vector2i = Vector2i(5, 1)
var pos_actual: Vector2i
var peça_actual: Array[Vector2i]
var tipus_propera_peça: int
var propera_peça: Array[Vector2i]

# Variables del joc
var punts: int
const RECOMPENSA: int = 100
var reproduint: bool = true

@export var passos_req: float = 10.0
@export var VELOCITAT: float = 0.3
var velocitat: float
@export var acceleracio: float = 0.25
var passos: Array[float]

# Inicialitza el joc
func _ready() -> void:
	joc_nou()
	hud.get_node("JocNou").pressed.connect(joc_nou)

func joc_nou():
	# Esborra tot el que quedés de l'anterior joc
	for i in range(ROWS):
		for j in range(COLS):
			var cella = Vector2i(j + 1, i + 1)
			$Capes/Fons.erase_cell(cella)
			capa_peça.erase_cell(cella)
	for i in range(CASELLA_PROPERA.y - 2, CASELLA_PROPERA.y + 2):
		for j in range(CASELLA_PROPERA.x - 2, CASELLA_PROPERA.x + 2):
			capa_peça.erase_cell(Vector2i(j,i))
	# Inicialitza variables
	passos = [0.0, 0.0, 0.0, 0.0]
	punts = 0
	velocitat = VELOCITAT
	reproduint = true
	# Amaga text de game over
	hud.get_node("FiJoc").hide()
	# Crea peça actual
	tipus_peça_actual = capa_peça.tria_atzar()
	pos_actual = pos_inicial
	peça_actual = capa_peça.peces[tipus_peça_actual].duplicate()
	# Crea propera peça
	tipus_propera_peça = capa_peça.tria_atzar(tipus_peça_actual)
	propera_peça = capa_peça.peces[tipus_propera_peça].duplicate()
	# Renderitza la peça inicial
	capa_peça.dibuixa_peça(peça_actual, pos_actual, tipus_peça_actual)
	capa_peça.dibuixa_peça(propera_peça, CASELLA_PROPERA, tipus_propera_peça)

func _process(_delta: float) -> void:
	if reproduint:
		if Input.is_action_pressed("ui_down"):
			passos[0] += 10
		elif Input.is_action_pressed("ui_left"):
			passos[1] += 10
		elif Input.is_action_pressed("ui_right"):
			passos[2] += 10
		elif Input.is_action_pressed("ui_up"):
			passos[3] += 3
		
		# Aplica moviment avall a cada interval
		passos[0] += velocitat
		for i in range(passos.size()):
			if passos[i] > passos_req:
				match i:
					0: mou_peça(Vector2i.DOWN)
					1: mou_peça(Vector2i.LEFT)
					2: mou_peça(Vector2i.RIGHT)
					3: mou_peça(Vector2i.ZERO, true)
				passos[i] = 0.0

func mou_peça(dir: Vector2i, rotacio: bool = false):
	if rotacio:
		var nova_pos = rotar_horari(peça_actual)
		for p in nova_pos:
			if not casella_lliure(p + pos_actual):
				return
		capa_peça.esborra_peça(peça_actual, pos_actual)
		peça_actual = nova_pos
		capa_peça.dibuixa_peça(peça_actual, pos_actual, tipus_peça_actual)
	elif pot_moure(dir):
		capa_peça.esborra_peça(peça_actual, pos_actual)
		pos_actual += dir
		capa_peça.dibuixa_peça(peça_actual, pos_actual, tipus_peça_actual)
	elif dir == Vector2i.DOWN:
		# Hi ha col·lisió amb el terra, resol fila
		aterra_peça()
		reemplaça_peça()
		comprova_fi_joc()

# Posa la propera peça com a actual i reseteja la propera peça
func reemplaça_peça():
	tipus_peça_actual = tipus_propera_peça
	peça_actual = propera_peça
	# Crea propera peça
	capa_peça.esborra_peça(propera_peça, CASELLA_PROPERA)
	tipus_propera_peça = capa_peça.tria_atzar(tipus_peça_actual)
	propera_peça = capa_peça.peces[tipus_propera_peça].duplicate()
	capa_peça.dibuixa_peça(propera_peça, CASELLA_PROPERA, tipus_propera_peça)
	pos_actual = pos_inicial

# Aplica una rotació de 90 graus en sentit horari a la peça al voltant del pivot (0,0)
func rotar_horari(pos: Array[Vector2i]) -> Array[Vector2i]:
	var nova: Array[Vector2i] = []
	for p in pos:
		nova.append(Vector2i(- p.y, p.x))
	return nova

# Comprova si la peça es pot moure en la direcció donada
func pot_moure(dir: Vector2i) -> bool:
	for p in peça_actual:
		if not casella_lliure(pos_actual + p + dir):
			return false
	return true

# Comprova si la casella donada està ocupada ara mateix per un mur
func casella_lliure(pos: Vector2i) -> bool:
	return $Capes/Fons.get_cell_source_id(pos) == -1

# Aterra la peça i canvia-la de capa
# A més, comprova si s'ha completat una línia
func aterra_peça():
	for p in peça_actual:
		capa_peça.erase_cell(pos_actual + p)
		$Capes/Fons.set_cell(pos_actual + p, 0, Vector2i(tipus_peça_actual, 0))
	# Ara, comprova cada fila que s'hagi pogut completar i compta-la
	var fila: int = ROWS
	while fila > 0:
		var esborra_fila = true
		for c in range(COLS):
			if casella_lliure(Vector2i(c + 1, fila)):
				esborra_fila = false
				break
		if esborra_fila:
			llisca_files(fila)
			punts += RECOMPENSA
			hud.get_node("Puntuacio").text = "PUNTS: " + str(punts)
			velocitat += acceleracio
			print(velocitat)
		else:
			fila -= 1

func llisca_files(fila: int):
	var atlas
	for i in range(fila, 1, -1):
		for j in range(COLS):
			atlas = $Capes/Fons.get_cell_atlas_coords(Vector2i(j + 1, i - 1))
			if atlas == Vector2i(-1,-1):
				$Capes/Fons.erase_cell(Vector2i(j+1, i))
			else:
				$Capes/Fons.set_cell(Vector2i(j+1, i), 0, atlas)

func comprova_fi_joc():
	for p in peça_actual:
		if not casella_lliure(p + pos_actual):
			hud.get_node("FiJoc").show()
			reproduint = false

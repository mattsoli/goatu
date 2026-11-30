class_name PlayerState
extends RefCounted
## Stato del giocatore durante un livello. Viene ricreato a ogni livello
## (il Game Bible prevede che si riparta sempre senza arma).

var definition: PlayerDefinition
## Armi raccolte nel livello, in ordine: i loro bonus si sommano.
var weapons: Array[WeaponDefinition] = []


static func create(p_definition: PlayerDefinition) -> PlayerState:
	var state: PlayerState = PlayerState.new()
	state.definition = p_definition
	return state


## Attacco totale: base + somma dei bonus di tutte le armi raccolte.
func get_attack() -> int:
	var attack: int = definition.attack
	for weapon: WeaponDefinition in weapons:
		attack += weapon.attack_bonus
	return attack


## Ultima arma raccolta (null = disarmato).
func get_last_weapon() -> WeaponDefinition:
	return weapons.back() if not weapons.is_empty() else null


## L'arma si aggiunge alle precedenti: il suo bonus va sempre in più.
func add_weapon(new_weapon: WeaponDefinition) -> void:
	weapons.append(new_weapon)

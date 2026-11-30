@tool
class_name WeaponDefinition
extends EntityDefinition
## Arma sulla board: la pedina la raccoglie entrando nella casella e il suo bonus
## si somma a quello delle armi già raccolte.

@export_group("Statistiche")
## Valore aggiunto all'attacco del giocatore (per il resto del livello).
@export_range(0, 999) var attack_bonus: int = 1


func create_entity() -> BoardEntity:
	return WeaponEntity.new(self)

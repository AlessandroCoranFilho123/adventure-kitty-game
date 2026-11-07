class_name Inventory
extends Node

## Componente de inventário do jogador (G9: sem limite de slots, uma
## entrada por item com quantidade acumulável, sem crafting).
## A estrutura é escalável: novos itens entram por `add_item` com um
## identificador estável. Sem itens no protótipo — a interface mostra o
## estado vazio até que o gameplay conceda itens reais.

signal changed

## itens: id → {id, name, description, count, color (placeholder visual)}
var _items: Dictionary = {}


func get_items() -> Array[Dictionary]:
	var list: Array[Dictionary] = []
	for id: String in _items:
		list.append(_items[id])
	list.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["name"] < b["name"])
	return list


func get_item_count(id: String) -> int:
	return int(_items.get(id, {}).get("count", 0))


func total_items() -> int:
	return _items.size()


func add_item(id: String, item_name: String, description: String, count: int = 1,
		color: Color = Color(0.6, 0.6, 0.6)) -> void:
	if _items.has(id):
		var entry: Dictionary = _items[id]
		entry["count"] = int(entry["count"]) + count
	else:
		_items[id] = {
			"id": id, "name": item_name, "description": description,
			"count": count, "color": color,
		}
	changed.emit()


func remove_item(id: String, count: int = 1) -> bool:
	if not _items.has(id) or int(_items[id]["count"]) < count:
		return false
	_items[id]["count"] = int(_items[id]["count"]) - count
	if int(_items[id]["count"]) <= 0:
		_items.erase(id)
	changed.emit()
	return true


func to_save_data() -> Dictionary:
	var data := {}
	for id: String in _items:
		data[id] = {
			"count": _items[id]["count"],
		}
	return data


func load_save_data(data: Dictionary) -> void:
	_items.clear()
	# Os nomes/descrições vêm das definições de item do jogo (futuras);
	# saves com ids desconhecidos preservam id e contagem.
	for id: String in data:
		var entry: Dictionary = data[id]
		_items[id] = {
			"id": id, "name": id.capitalize(), "description": "",
			"count": int(entry.get("count", 1)), "color": Color(0.6, 0.6, 0.6),
		}
	changed.emit()

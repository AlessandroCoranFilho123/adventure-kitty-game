extends SceneTree

## Smoke test do protótipo 3D (TEST_PLAN.md — migração 2D→3D, ADR-012).
## Execução: godot --headless --path . --script res://tests/smoke_proto3d.gd
## Valida em execução real da cena: carregamento da arena, movimento relativo
## à câmera, follow/orientação da câmera, lock-on (adquirir/trocar/soltar),
## detecção espacial de acerto, regra do parry perfeito (postura de Neko
## preservada e postura do inimigo reduzida), i-frames da esquiva, quebra de
## postura e a cadeia IA→telegraph→ataque→dano no espaço 3D.

const APPROACH_FRAMES: int = 40
const ATTACK_FRAMES: int = 40
const AI_FRAMES: int = 450


func _initialize() -> void:
	_run()


func _run() -> void:
	print("=== Adventure Kitty — Smoke test do protótipo 3D ===")
	var scene: PackedScene = load("res://scenes/prototype3d/arena_3d.tscn")
	if scene == null:
		_fail("arena 3D não carregou")
		return
	var arena: Node = scene.instantiate()
	root.add_child(arena)
	await process_frame

	var player := arena.get_node("Player") as Player3D
	if player == null:
		_fail("Player3D ausente na arena")
		return
	var enemies := get_nodes_in_group("enemies")
	if enemies.size() < 3:
		_fail("esperava 3 inimigos na arena 3D")
		return

	# 1. Movimento relativo à câmera: move_up desloca o player.
	var start_pos := player.global_position
	Input.action_press("move_up")
	for i in range(APPROACH_FRAMES):
		await physics_frame
	Input.action_release("move_up")
	var moved := player.global_position - start_pos
	moved.y = 0.0
	if moved.length() < 0.5:
		_fail("movimento não respondeu ao input (deslocamento %.2f)" % moved.length())
		return
	print("1. Movimento OK: deslocamento de %.2f m" % moved.length())

	# 2. Câmera segue o player e fica atrás olhando para ele (SpringArm).
	await physics_frame
	var camera := player.camera_rig.camera
	var cam_to_player := player.global_position - camera.global_position
	if cam_to_player.length() < 1.0:
		_fail("câmera não acompanhou o player")
		return
	var view := -camera.global_transform.basis.z
	if view.dot(cam_to_player.normalized()) < 0.7:
		_fail("câmera não está olhando para o player (orientação do SpringArm)")
		return
	print("2. Câmera OK: segue o player a %.2f m, olhando para ele" % cam_to_player.length())

	# 3. Lock-on: adquirir o mais próximo, trocar e soltar.
	player.lock_on.acquire()
	if not player.lock_on.has_target():
		_fail("lock-on não adquiriu alvo")
		return
	var first_target := player.lock_on.target
	player.lock_on.switch_target()
	if player.lock_on.target == first_target:
		_fail("switch_target não trocou o alvo (2 inimigos vivos em alcance)")
		return
	player.lock_on.clear()
	if player.lock_on.has_target():
		_fail("clear não soltou o alvo")
		return
	print("3. Lock-on OK: adquirir → trocar → soltar")

	# 4. Detecção espacial: inimigo 1,6 m à frente do player leva dano.
	var enemy := first_target as Enemy3D
	var enemy_hp0 := enemy.health.current_health
	var front := player.global_position + player.facing() * 1.6
	enemy.global_position = Vector3(front.x, 0.4, front.z)
	# Isola os outros inimigos para o duelo controlado.
	for other in enemies:
		if other != enemy:
			(other as Node3D).global_position = Vector3(-18.0, 0.4, -18.0)
	player._start_attack()
	for i in range(ATTACK_FRAMES):
		await physics_frame
	if enemy.health.current_health >= enemy_hp0:
		_fail("ataque não acertou o inimigo à frente (detecção espacial)")
		return
	print("4. Acerto espacial OK: HP do inimigo %.0f → %.0f" % [enemy_hp0, enemy.health.current_health])

	# 5. Parry perfeito: postura de Neko PRESERVADA, postura do inimigo reduzida.
	player._start_parry_window()
	var player_hp0 := player.health.current_health
	var player_posture0 := player.posture.current_posture
	var enemy_posture0 := enemy.posture.current_posture
	player.receive_hit(enemy._build_attack(), enemy.get_node("Hitbox"))
	if player.health.current_health != player_hp0:
		_fail("parry perfeito causou dano de vida")
		return
	if player.posture.current_posture != player_posture0:
		_fail("parry perfeito consumiu a postura de Neko (regra G3 violada)")
		return
	if enemy.posture.current_posture < enemy_posture0 + CombatDefaults.PERFECT_PARRY_ENEMY_POSTURE_DAMAGE:
		_fail("parry perfeito não reduziu a postura do inimigo (regra G3 violada)")
		return
	if enemy.state != Enemy3D.State.FLINCHED:
		_fail("parry perfeito não interrompeu o atacante (flinch)")
		return
	print("5. Parry perfeito OK: G3 preservada (postura de Neko intacta, inimigo flinch)")

	# 6. I-frames da esquiva: acerto durante a esquiva é evadido.
	player._start_dodge(Vector2.ZERO)
	var hp_before_dodge := player.health.current_health
	player.receive_hit(enemy._build_attack(), enemy.get_node("Hitbox"))
	if player.health.current_health != hp_before_dodge:
		_fail("i-frames da esquiva não evitaram o dano")
		return
	print("6. Esquiva OK: i-frames evadiram o acerto")

	# 7. Quebra de postura do inimigo → stagger.
	enemy.posture.add_damage(CombatDefaults.ENEMY_MAX_POSTURE)
	if enemy.state != Enemy3D.State.STAGGERED:
		_fail("quebra de postura não deixou o inimigo em stagger")
		return
	print("7. Quebra de postura OK: inimigo vulnerável (stagger)")

	# 8. XP (N24): a morte do monstro contabiliza XP diretamente no jogador;
	# valores confirmados de O5 (5 corações iniciais, postura 60).
	var other := get_nodes_in_group("enemies")[1] as Enemy3D
	var xp_before := player.xp_total
	other.health.take_damage(other.health.current_health)
	if player.xp_total < xp_before + CombatDefaults.ENEMY_XP:
		_fail("XP não contabilizado na morte do monstro")
		return
	if player.health.max_health != CombatDefaults.PLAYER_MAX_HEALTH:
		_fail("vida máxima de Neko deveria ser 10 meios-corações (5 corações)")
		return
	if player.posture.max_posture != CombatDefaults.PLAYER_MAX_POSTURE:
		_fail("postura máxima de Neko deveria ser 60")
		return
	print("8. XP/O5 OK: +%.0f EXP na morte; 5 corações iniciais; postura 60" % CombatDefaults.ENEMY_XP)

	# 9. Cadeia de IA completa: detectar → perseguir → telegraph → ataque → dano.
	player.respawn(Vector3(0.0, 0.4, 8.0))
	enemy.global_position = Vector3(0.0, 0.4, 2.0)
	var player_hp_start := player.health.current_health
	for i in range(AI_FRAMES):
		await physics_frame
		if player.health.current_health < player_hp_start:
			break
	if player.health.current_health >= player_hp_start:
		_fail("cadeia de IA não causou dano ao player (perseguição/telegraph/ataque)")
		return
	print("9. Cadeia de IA OK: inimigo detectou, perseguiu, telegraphou e acertou Neko")

	# 10. Esquiva/dash (G19): direções, sem direção, cooldown e postura.
	player.respawn(Vector3(0.0, 0.4, 8.0))
	await physics_frame
	await physics_frame
	var posture0 := player.posture.current_posture

	# Frente (câmera yaw 0 → -Z).
	var d_start := player.global_position
	player._start_dodge(Vector2(0, -1))
	for i in 20:
		await physics_frame
	var d_moved := player.global_position - d_start
	if not (d_moved.z < -1.0 and absf(d_moved.x) < 0.3):
		_fail("esquiva frontal não moveu em -Z (dz=%.2f dx=%.2f)" % [d_moved.z, d_moved.x])
		return
	print("   esquiva frontal: dz=%.2f" % d_moved.z)
	await _dodge_cooldown_wait(player)

	# Direita (+X) e diagonal frente-direita.
	d_start = player.global_position
	player._start_dodge(Vector2(1, 0))
	for i in 20:
		await physics_frame
	d_moved = player.global_position - d_start
	if not d_moved.x > 1.0:
		_fail("esquiva à direita não moveu em +X")
		return
	await _dodge_cooldown_wait(player)
	d_start = player.global_position
	player._start_dodge(Vector2(1, -1))
	for i in 20:
		await physics_frame
	d_moved = player.global_position - d_start
	if not (d_moved.x > 0.8 and d_moved.z < -0.8):
		_fail("esquiva diagonal não moveu em +X/-Z")
		return
	await _dodge_cooldown_wait(player)

	# Sem direção: segue a orientação atual de Neko (facing -Z).
	d_start = player.global_position
	player._start_dodge(Vector2.ZERO)
	for i in 20:
		await physics_frame
	d_moved = player.global_position - d_start
	if not d_moved.z < -1.0:
		_fail("esquiva sem direção não seguiu o facing")
		return

	# Cooldown: segunda esquiva imediata é ignorada.
	var before := player.global_position
	player._start_dodge(Vector2(1, 0))
	for i in 6:
		await physics_frame
	if not (player.state == Player3D.State.DODGING or player.global_position.distance_to(before) < 0.4):
		_fail("cooldown não limitou a repetição da esquiva")
		return

	# Postura não é consumida pela esquiva.
	if player.posture.current_posture > posture0 + 0.001:
		_fail("esquiva consumiu postura (deveria ser isenta)")
		return
	print("10. Esquiva/dash OK: direções, facing, cooldown e isenção de postura (G19)")

	print("SMOKE OK: fundação 3D funcional (movimento, câmera, lock-on, combate espacial).")
	quit(0)


func _dodge_cooldown_wait(player: Player3D) -> void:
	# Aguarda o cooldown da esquiva expirar (0,5 s + margem).
	for i in 36:
		await physics_frame


func _fail(reason: String) -> void:
	printerr("SMOKE FALHOU: %s" % reason)
	quit(1)

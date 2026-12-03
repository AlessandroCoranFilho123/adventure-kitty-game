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

	# 3. Lock-on: adquirir o mais próximo, trocar e soltar. Posiciona Neko
	# entre os dois inimigos vivos mais próximos para garantir 2 candidatos
	# no raio do lock-on (mesmo hardening do live_validation — da posição
	# de origem só o EnemyA fica dentro dos 11 m e a troca não tem par).
	var living: Array[Node3D] = []
	for node in enemies:
		var e := node as Enemy3D
		if e != null and e.is_lockable():
			living.append(e)
	if living.size() >= 2:
		player.global_position = (living[0].global_position + living[1].global_position) / 2.0 \
				+ Vector3(0, 0.4, 3)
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

	# --- Suíte L3 (AK-001..004, 008, 009, 120, 010; D1..D4) ------------------
	var foe: Enemy3D = (load("res://scenes/prototype3d/enemy_3d.tscn") as PackedScene).instantiate()
	root.add_child(foe)
	await physics_frame
	await physics_frame

	# Reposiciona o inimigo sobre o chão (não embutido no Floor) para que
	# o knockback do AK-009 seja aplicado por move_and_slide sem ser
	# bloqueado por sobreposição com o colisor do chão. Mantém _player nulo
	# para o inimigo ficar parado (necessário ao AK-008).
	foe.global_position = Vector3(0, 2.0, 0)
	await physics_frame
	await physics_frame

	# D1: o ataque inimigo não carrega pressão de postura (golpes diretos
	# em Neko causam exclusivamente dano de vida).
	if foe._build_attack().posture_damage != 0.0:
		_fail("D1: ataque inimigo deveria carregar posture_damage 0")
		return

	# AK-002: parries perfeitos quebram a postura e STAGGERED não é
	# rebaixado para FLINCHED.
	var pressao := AttackData.new()
	pressao.damage = 0.0
	var quebrou := false
	for i in 6:
		CombatResolver.apply_outcome(foe, foe, pressao, CombatResolver.Outcome.PERFECT_PARRY)
		if foe.posture.is_broken:
			quebrou = true
			break
	if not quebrou or foe.state != Enemy3D.State.STAGGERED:
		_fail("AK-002: quebra de postura não terminou em STAGGERED")
		return

	# D4: inimigo em stagger recebe ×1,5 de dano (10 → 15).
	var golpe := AttackData.new()
	golpe.damage = 10.0
	golpe.posture_damage = 10.0
	var fonte := Node3D.new()
	root.add_child(fonte)
	var hp0 := foe.health.current_health
	foe.receive_hit(golpe, fonte)
	if not is_equal_approx(foe.health.current_health, hp0 - 15.0):
		_fail("D4: dano em stagger deveria ser 15 (×1,5), foi %.1f" % (hp0 - foe.health.current_health))
		return

	# Fim do stagger: recuperação e AK-008 — cabeça/pernas voltam à pose
	# neutra (sem "cabeça torta" persistente).
	for i in 135:
		await physics_frame
	if foe.state != Enemy3D.State.IDLE and foe.state != Enemy3D.State.CHASE:
		_fail("AK-002: inimigo deveria sair do stagger para CHASE/IDLE")
		return
	if foe.visual.head.rotation.length() > 0.05:
		_fail("AK-008: cabeça do inimigo permanece torta após o stagger")
		return

	# AK-009: o empurrão sobrevive ao estado (inimigo se desloca).
	fonte.global_position = foe.global_position - Vector3(2.0, 0.0, 0.0)
	var pos_antes := foe.global_position
	foe.on_hit_taken(golpe, fonte)
	for i in 12:
		await physics_frame
	if foe.global_position.distance_to(pos_antes) < 0.1:
		_fail("AK-009: knockback não desloca o inimigo")
		return

	# AK-002: um segundo ciclo de quebra funciona após a recuperação.
	quebrou = false
	for i in 6:
		CombatResolver.apply_outcome(foe, foe, pressao, CombatResolver.Outcome.PERFECT_PARRY)
		if foe.posture.is_broken:
			quebrou = true
			break
	if not quebrou or foe.state != Enemy3D.State.STAGGERED:
		_fail("AK-002: segundo ciclo de quebra falhou")
		return

	# AK-004: o cadáver cai (visual.tick roda no estado DEAD).
	foe.health.take_damage(foe.health.max_health)
	for i in 45:
		await physics_frame
	if foe.visual.root.rotation.x > -1.0:
		_fail("AK-004: cadáver não desmorona (visual.tick ausente em DEAD)")
		return
	foe.queue_free()
	await physics_frame

	# AK-003: levar um golpe durante a janela ativa encerra a hitbox.
	player.hitbox.begin_attack()
	if not player.hitbox.is_active():
		_fail("AK-003: hitbox deveria estar ativa antes do teste")
		return
	player.on_hit_taken(golpe, fonte)
	if player.hitbox.is_active():
		_fail("AK-003: hitbox-fantasma ativa após levar dano")
		return
	for i in 15:
		await physics_frame

	# AK-120: toque de esquiva perto do fim do cooldown é retido no buffer
	# e executa quando a janela reabre (não é descartado).
	player.state = Player3D.State.IDLE
	player._start_dodge(Vector2(1, 0))
	for i in 25:
		await physics_frame
	player._dodge_buffer_left = CombatDefaults.INPUT_BUFFER_WINDOW
	var esquivou := false
	for i in 30:
		await physics_frame
		if player.state == Player3D.State.DODGING:
			esquivou = true
			break
	if not esquivou:
		_fail("AK-120: esquiva bufferizada durante o cooldown foi descartada")
		return
	await _dodge_cooldown_wait(player)

	# D3: cooldown entre tentativas de reabrir a janela de parry; o
	# bloqueio normal permanece disponível. Bloco é mantido pressionado
	# durante a janela (sem isso ela fecha para IDLE no primeiro tick).
	player.state = Player3D.State.IDLE
	Input.action_press("block")
	if not player._start_parry_window():
		Input.action_release("block")
		_fail("D3: janela de parry deveria abrir sem cooldown pendente")
		return
	player._parry_window_elapsed = CombatDefaults.PARRY_WINDOW
	await physics_frame
	await physics_frame
	if player.state != Player3D.State.BLOCKING:
		Input.action_release("block")
		_fail("D3: janela expirada deveria cair em BLOCKING")
		return
	if player._start_parry_window():
		Input.action_release("block")
		_fail("D3: janela reabriu durante o cooldown")
		return
	await _dodge_cooldown_wait(player)
	if not player._start_parry_window():
		Input.action_release("block")
		_fail("D3: janela não reabriu após o cooldown")
		return
	Input.action_release("block")
	player.state = Player3D.State.IDLE
	print("11. Combate L3 OK: postura por golpe (AK-001), stagger priorizado (AK-002), hitbox (AK-003), cadáver (AK-004), pose (AK-008), knockback (AK-009), buffer (AK-120), D1/D3/D4")

	print("SMOKE OK: fundação 3D funcional (movimento, câmera, lock-on, combate espacial).")
	quit(0)


func _dodge_cooldown_wait(player: Player3D) -> void:
	# Aguarda o cooldown da esquiva expirar (0,5 s + margem).
	for i in 36:
		await physics_frame


func _fail(reason: String) -> void:
	printerr("SMOKE FALHOU: %s" % reason)
	quit(1)

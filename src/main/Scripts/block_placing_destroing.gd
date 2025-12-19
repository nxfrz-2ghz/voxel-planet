extends Node

@onready var m := $"/root/Main"

var arm_anim_player: AnimationPlayer


func _physics_process(_delta: float) -> void:
	if !m.game: return
	if !arm_anim_player: arm_anim_player = m.player.get_node_or_null("Head/RightArm/Visual/AnimationPlayer")
	
	if Input.is_action_pressed("lbm") and !arm_anim_player.is_playing():
		if m.player.raycast.is_colliding():
			if m.player.raycast.get_collider().has_method("destroy_block"):
				m.player.raycast.get_collider().destroy_block(m.player.raycast.get_collision_point() - m.player.raycast.get_collision_normal())
				arm_anim_player.play("crack")
	
	if Input.is_action_pressed("rbm") and !arm_anim_player.is_playing():
		if m.player.raycast.is_colliding() and m.hud.hotbar.inv.inventory[m.hud.hotbar.inv.current_hotbar_item]:
			if m.player.raycast.get_collider().has_method("place_block"):
				m.player.raycast.get_collider().place_block(m.player.raycast.get_collision_point() + m.player.raycast.get_collision_normal(), m.hud.hotbar.inv.get_current_item_id())
				arm_anim_player.play("cd")

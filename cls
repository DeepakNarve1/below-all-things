[1mdiff --git a/scenes/player/player.gd b/scenes/player/player.gd[m
[1mindex ec7fddd..e4e17fb 100644[m
[1m--- a/scenes/player/player.gd[m
[1m+++ b/scenes/player/player.gd[m
[36m@@ -1,15 +1,42 @@[m
 [m
 extends CharacterBody2D[m
 [m
[32m+[m[32m@export_group("Horizontal Movement")[m
 ## Maximum horizontal movement speed in pixels per second.[m
 @export var move_speed: float = 320.0[m
 [m
[32m+[m[32m@export_group("Vertical Movement")[m
[32m+[m[32m## Downward acceleration in pixels per second squared.[m
[32m+[m[32m@export var gravity: float = 1600.0[m
 [m
[31m-func _physics_process(_delta: float) -> void:[m
[32m+[m[32m## Initial upward velocity when jumping.[m
[32m+[m[32m@export var jump_velocity: float = -880.0[m
[32m+[m
[32m+[m[32m## Maximum downward velocity.[m
[32m+[m[32m@export var max_fall_speed: float = 1200.0[m
[32m+[m
[32m+[m
[32m+[m[32mfunc _physics_process(delta: float) -> void:[m
[32m+[m	[32m_handle_gravity(delta)[m
[32m+[m	[32m_handle_jump()[m
 	_handle_horizontal_movement()[m
[32m+[m
 	move_and_slide()[m
 [m
 [m
[32m+[m[32mfunc _handle_gravity(delta: float) -> void:[m
[32m+[m	[32mif not is_on_floor():[m
[32m+[m		[32mvelocity.y = minf([m
[32m+[m			[32mvelocity.y + gravity * delta,[m
[32m+[m			[32mmax_fall_speed[m
[32m+[m		[32m)[m
[32m+[m
[32m+[m
[32m+[m[32mfunc _handle_jump() -> void:[m
[32m+[m	[32mif Input.is_action_just_pressed("jump") and is_on_floor():[m
[32m+[m		[32mvelocity.y = jump_velocity[m
[32m+[m
[32m+[m
 func _handle_horizontal_movement() -> void:[m
 	var direction: float = Input.get_axis([m
 		"move_left",[m

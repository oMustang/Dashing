class_name MovementTuning
extends Resource

# Independently tuned Rivals-style starting values; not extracted game constants.
@export var ground_speed: float = 8.0
@export var ground_acceleration: float = 150.0
@export var crouch_speed: float = 3.0
@export var air_acceleration: float = 34.0
@export var air_turn_rate: float = 300.0
@export var air_cap: float = 10.0
@export var gravity: float = 38.0
@export var jump_height: float = 1.25
@export var dash_speed: float = 16.0
@export var dash_duration: float = 0.15
@export var dash_cooldown: float = 1.0
@export var slide_speed: float = 11.2
@export var slide_boost: float = 1.0
@export var slide_min_speed: float = 3.0
@export var slide_duration: float = 0.65
@export var slide_friction: float = 5.0
@export var slide_steering: float = 20.0 # Degrees per second.
@export var slide_slope_force: float = 0.5
@export var slide_cooldown: float = 0.18
@export var slide_buffer: float = 0.14
@export var momentum_cap: float = 13.5
@export var momentum_ground_drag: float = 18.0
@export var landing_chain_window: float = 0.16
@export var slide_jump_height: float = 1.35
@export var ramp_jump_transfer: float = 0.8
@export var ramp_jump_boost_cap: float = 3.0
@export var ramp_glide_lift_cap: float = 3.0
@export var air_slide_cuts_jump: bool = true
@export var step_height: float = 0.32
@export var coyote_time: float = 0.075
@export var jump_buffer: float = 0.12

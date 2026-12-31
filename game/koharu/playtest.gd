extends "res://pastel/after_class.gd"

# The sandbox owns all input, collisions, rewards and cooldowns.
var actor=preload("res://koharu/profile.gd").new()
func _ready():
	super()
	actor.load_costume("res://koharu/")
func reset():
	super()
	actor.reset_motion()
func _process(dt):
	super(dt)
	if not resting and not ended:
		actor.advance(minf(dt,.1),x,face,speed,contact,dodge/cfg.dodge_duration)
func figure(at,dir,boy,shock,love,pace,beat):
	if boy: return super(at,dir,boy,shock,love,pace,beat)
	# Replace the sandbox's simple sprite hop with the articulated jump.
	var origin=at+Vector2(0,93*sin(PI*dodge/cfg.dodge_duration))
	var eye=actor.paint(self,origin,dir)
	return eye-Vector2(dir*31,5)

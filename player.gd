extends Area2D
# variables in godot start with the word var and do not use types for simple variables - int,float,string
#there is an optional property you can add to the variable called @export
#@export allows the variable to show up on the inpsector window and can be modified outside of the script

#signals are used to signal an event to another node.  We use this when communication between scenes usually
#we just use the word signal and give it a name
#there are also built-in signals we can use that godot provides

#these are custom signals
signal pickup
signal hurt

@export var speed = 350
#vector - a 2d location or xy coordinate that allows us to manipulate poisiton and movement
#we can default a vector to 0,0 by using the Vector2.ZERO property
var velocity = Vector2.ZERO
var screensize = Vector2(480,720)


#video games work on a constant loop...they check for things like button presses, and collisions every frame
#thus, we have a couple of built in functions that allows us to check for certain things during a process
#there is func _process() - checks every frame for an event, button press, or collision
#there is the start() function which runs once...for whatever reason it does not have _ before it
#this will be talked later func phyics_process() that checks things at constant intervals to provide physics forces

#functions are actions that are like the verb of the programming world
#functions take in arguments - things in between the parenthesis in a function  ...ie print(hello) - hello is the argument
#later on, we will make our own functions that can take in data and that function will run when an event happens

func start():
	set_process(true)
	position = screensize / 2
	$AnimatedSprite2D.animation = "idle"

#process function to check for button presses
#godot runs functions by saying the work func functionname
#built in functions in godot have a _ before the function name
func _process(delta):
	#checks for our button presses for left,right,up,down
	velocity = Input.get_vector("ui_left","ui_right","ui_up","ui_down")
	position += velocity * speed * delta
	#to keep our character on screen, we can use clamp() to clamp our character to the screensize
	#since position is a vector, we can grab it x axis and y axis
	
	position.x = clamp(position.x,0, screensize.x)
	position.y = clamp(position.y,0,screensize.y)
	
	#lets animate our character
	#we can choose our animation by checking our velocity
	#remember in game engines we do 0,0 is the upper left hand part of the screen.  than means if we move down on the y axis, we are using a positive number
	if velocity.length() > 0:
		#we can call a node to perform an action
		#to grab a node use the $nodesname
		#actions or properties we want to access in a node is separated by a .
		$AnimatedSprite2D.animation = "run"
	else:
		$AnimatedSprite2D.animation = "idle"
		
	if velocity.x != 0:
		$AnimatedSprite2D.flip_h = velocity.x < 0
		
	
#this is our first custom function.  To make one just say func functionname() and then code it
func die():
	$AnimatedSprite2D.animation = "hurt"
	set_process(false)
	

func _on_area_entered(area):
	#we can give the play specific directions on what we want to do when we enter a specific area of another scene
	if area.is_in_group("coins"):
		area.pickup()
		pickup.emit("coin")
	if area.is_in_group("obstacles"):
		hurt.emit()
		die()
	if area.is_in_group("powerup"):
		area.pickup()
		pickup.emit("powerup")
	
	
	

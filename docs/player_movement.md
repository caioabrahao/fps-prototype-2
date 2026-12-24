# Player Movement

I added a lot of stuff into player movement, and i just wanna write it down to remember later cuz its quite cool:
	
	- Basic Movement (Walk, Jump, Look Around)
	- Crouching (Crouch to change size and fit in smaller areas)
	- Ceiling Check (Dont "uncrouch" when your player cant fit into that area)
	- Procedural camera bob (Using a Figure-8 Wave Pattern to animate the camera when walking)
	- Coyote Time and Jump Buffering
	- Landing Dip Camera Animation
	
Im also using increased gravity in the physics engine to make eveything feel snappy. Fast acceleration and calculating ground friction
so moving FEELS instant but it actually isnt.

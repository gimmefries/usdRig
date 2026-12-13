title: Lesson 1: Your first keyframes
blender: Key the cube with I, choosing Location, Rotation and Scale, move it with G, turn it with R and key it again.
summary: Open the cube shot and turn to the front view, then select the cube, key it on frame 1, slide and turn it on frame 100, key it again, and play it back.
# Opening: the shot, the cube's control and the front view.
run: course
view: -6 0 -3 6 4 3
range: 1 250
cube: 0 0
# Setup, not recorded: let the shot load. ovRig frames the whole shot when it opens.
wait 40
rec on
hold 20
say: Hey, and welcome! Today you're going to make your very first animation in ovRig, and all it takes is getting this little cube to move.
say: The big area here is the viewport, and this strip along the bottom is the timeline. Pretty much everything we do happens right in those two spots.
say: See the wire box around the cube? That's its control, and it's called Cube. Grab that, and you've got the whole cube, eyes and all.
hovercube
hold 25
say: The Cube control has nine channels: location, rotation and scale, each one along X, Y and Z. Those nine are what you'll be keying.
hold 20
say: Its pivot sits right in the middle of its base. So the cube turns around its feet, and when you scale it, it grows up from the floor.
hold 30
say: To look around, hold Alt and drag. Left button orbits, middle button pans, and right button zooms. And if you ever get lost, just hit F to frame the whole shot again.
say: Animating is way easier in a straight-on view. So hold Alt and drag with the left button until you're looking at the cube right from the front. Nice.
orbitfront
hold 20
key f
hold 30

# Keyframes: recording is already on.
hold 15
say: Okay, keyframes. A keyframe just stores where the cube is at one moment in time. Give ovRig a few of them, and it figures out every frame in between for you.
say: First up, click the cube's wire box to select it. You'll see its outline light up.
clickcube
hold 20
say: We're on frame 1. Hit S to set a key. ovRig keys all nine channels at once, same as Blender's Location, Rotation and Scale. And look, a little mark pops up on the timeline. If you're coming from Blender, this is your I key.
key s
hold 30
say: Now click frame 100 on the timeline.
frame 100
hold 15
say: Press W for the move tool. That's G in Blender. See that small square in the middle of the arrows? It sits right at the middle of the cube's base, which is its pivot. Drag it up a bit and over toward the wall, so the cube has room to tip over next to it.
key w
hold 10
moveto 3 1
hold 15
say: Now press E for the rotate tool, which is R in Blender. Grab the blue ring, the one facing you, and tip the cube a quarter turn onto its side, like it just rolled there. Notice it turns around its pivot, right at the middle of its base.
key e
hold 10
turn -90
hold 15
say: Hit S to key that new pose. Oh, and one more key to remember: in ovRig, R is scale, the job S does in Blender, because S is busy setting keys.
key s
hold 25
say: Press Home to jump back to frame 1, and let's play it. Look at that! ovRig fills in every frame between your two keys.
key home
hold 10
play 99
hold 20
say: Quick note: in Blender you can key just one channel, like rotation only. In ovRig, S always keys all nine. If you want to key a single curve, use the I key in the graph editor, and we'll get to that in lesson 3.
hold 20

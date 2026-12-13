title: Lesson 3: The graph editor
blender: Open the Graph Editor, move keys with G, drag handles for a hard stop, and press T to pick Constant, Linear or Bezier.
summary: Open the graph editor, read the cube's curves, step through the tangent types, give the cube a hard stop at the wall, and delete a key.
# Setup, not recorded: the course records in one run, so the keys from lessons 1 and 2 are still here.
select Cube
wait 5
rec on
hold 15
say: Alright, now let's open up the graph editor.
say: So the timeline shows when your keys are. The graph editor shows how the cube actually gets from one key to the next. Press G to open it over the viewport.
key g
hold 20
say: Hit A to frame every curve. Each curve is one of the cube's channels. Time runs across the editor, and the value runs up it.
key a
hold 30
say: Click the key where the cube's sideways curve reaches the wall, on frame 100.
click $GE_TX_KEY
hold 25
say: Okay, tangents. They decide how a curve leaves and enters a key. The buttons along the top of the editor set them: auto, spline, linear, flat and step. Step is Blender's Constant, linear is Linear, and auto and spline are Blender's Bezier. And T flips the key between auto and spline.
key t
hold 20
key t
hold 20
say: Right now the cube slows down right before it touches the wall. For a hard stop, it needs to arrive at full speed. So click Linear on the editor's bar. See how the curve now runs straight into the key? The cube hits the wall and stops dead. Nice and punchy.
click $GE_LINEAR
caption: Linear
hold 30
say: Keys with spline or flat tangents have handles. Drag the end of a handle to shape the curve yourself, and press B to let the two sides move on their own.
hold 20
say: Press Delete to remove the selected key, like X does in Blender. And Control Z brings it right back.
key delete
hold 20
key ctrl+z
hold 20
say: Right-click anywhere in the graph editor for everything else: inserting keys with I, buffer curves to compare before and after, and the options. Press G again to close it.
menu $GE_EMPTY
hold 40
key escape
hold 10
key g
hold 15
say: Let's play it back, and watch the cube smack into that wall.
key home
hold 5
play 119
hold 25

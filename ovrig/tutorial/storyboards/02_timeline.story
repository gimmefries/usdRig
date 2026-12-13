title: Lesson 2: The timeline
blender: Space plays, the jump buttons hop between keyframes, the End field sets the last frame, G in the timeline moves keys in time, Shift D duplicates one to make a pause, and X deletes keys.
summary: Scrub and play, jump between keys, set the end of the range, move a key in time, and copy a key to make the cube wait.
# Setup, not recorded: the course records in one run, so the cube and its keys from lesson 1 are still here.
select Cube
wait 5
key w quiet
wait 3
rec on
hold 15
say: Alright, the timeline. This is where you control time. Drag along its top row to scrub back and forth, and watch the cube move.
scrub 1 100 50
hold 10
scrub 100 40 30
hold 15
say: Space plays and stops, just like in Blender. Home and End jump to the first and last frame.
play 60
hold 10
key end
hold 15
key home
hold 15
say: The comma and full stop keys hop to the previous and next key, like Blender's jump to keyframe buttons. Super handy.
key .
hold 20
key ,
hold 20
say: This shot runs to frame 250, which is Blender's default. That bar along the very bottom is the playback range. Drag its right handle in to frame 120. Same thing as changing Blender's end frame.
rangeend 120
hold 25
say: Want to change when a key happens? Just drag its mark with the middle mouse button. Let's slide the second key from 100 to 70, and now the cube reaches the wall sooner. In Blender's timeline, that's G.
slidekey 100 70
hold 25
say: Control Z undoes any step, and Control Shift Z redoes it. Let's undo that move.
key ctrl+z
hold 20
say: Now, to make the cube wait before it moves, hold Shift and middle-drag the first key to frame 20. That copies the key, like Shift D in Blender, so the cube just sits still for 20 frames.
slidekey 1 20 copy
hold 20
key home
hold 5
play 119
hold 15
say: To change a pose, go to its frame, move the cube, and press S again. The new key replaces the old one. We'll delete keys in the graph editor in the next lesson. One heads up: ovRig doesn't have auto keying yet, so remember to press S after every pose you want to keep.
hold 25

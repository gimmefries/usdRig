# Viewport widgets

A rig can bring its own viewport handles: rings on the joints, a curve through
a tail, a slider pinned to a corner. `RigExecWidget` prims describe each handle
as scene data, and a payload on a `RigExecControl` adds them, so a character's
handles version, layer and ship with its rig.

**Status: schema only.** No host draws or drags a widget yet, and
`RigExecWidgetAPI` on a control changes nothing in usdview. The types, their
registration, an example and a test of the example exist, so that a host can be
written against them. The ops below name what the first host should register.

## How a host reads one

Everything is stated on a prim. Nothing is inferred from a prim's name or
position, except the owner.

| Question | Where the answer is |
| --- | --- |
| Is this a widget? | The prim's type is `RigExecWidget`, or a control has `RigExecWidgetAPI` applied |
| What to draw | `rigExec:widget:kind` and the `guide:` attributes |
| What it moves with | `rel guide:source`, the evaluated frames of those joints or controls |
| What it drives | `rel rigExec:widget:drives`, avars in order |
| What a drag does | `rel rigExec:widget:callbacks`, to a `RigExecWidgetCallback` and its `rigExec:callback:ops` |
| How far a value may go | The avar's own `limits` customData |
| What a pick selects | The owner, the nearest `RigExecControl` above the widget |

A drag edits avars and nothing else. Joints already listen to those avars
through connections, so the widget never names the joint it bends:

```
drag Ring2 -> callback Bend -> Tail.avars:curl2 -> joint Tail2 -> guide:source moves Ring2
```

## What goes in the payload

A payload can only target prims inside its own root. USD drops a target that
points outside it and reports a composition error. Joints are normally outside,
so the parts split this way:

| In the payload | In the rig |
| --- | --- |
| The widgets, their kind and `guide:` shape | `guide:source`, as an `over` on each widget |
| `rigExec:widget:drives`, as avars on the payload's root prim | The avars themselves, with their `limits` |
| `rigExec:widget:callbacks` and the callback prims | The joints' connections to those avars |

USD remaps the payload's root to whichever control loads it, so
`</TailRings.avars:curl1>` becomes `</BallTail/Rig/Ball/Tail.avars:curl1>`. The
same payload works on any control that has avars with those names.

`docs/examples/viewport_widgets.usda` is a ball with a three-joint tail:

- `viewport_widgets/tail_rings.usda` has one ring per joint. The rings share
  one callback.
- `viewport_widgets/tail_curve.usda` has a curve with a knot per joint. Dragging
  a knot bends its neighbors too.
- `viewport_widgets/ball_cage.usda` has no widget. It applies
  `RigExecWidgetAPI` to the control itself, so the control's own guide shape
  gets a drag.

## Callbacks

A callback is a list of registered op names and their settings. It is never a
script, so opening a rig runs nobody's code. The first op turns the gesture into
one value per driven avar. Each later op maps those values to new ones.

| Op | Does | Settings |
| --- | --- | --- |
| `grabPoint` | Solves for the values that keep the grabbed point under the pointer | |
| `angleDelta` | Turns the drag into an angle change at the grabbed handle | |
| `slideDelta` | Turns the drag along a track into a change at the grabbed handle | |
| `falloff` | Spreads the change to neighboring drives | `inputs:falloff:width` |
| `ramp` | Weights the change along the list | `inputs:ramp:power` |
| `snap` | Rounds each value | `inputs:snap:step` |
| `clamp` | Holds each value to its avar's `limits`, soft range first | |
| `reset` | Returns each avar to its default | |

A host that does not know an op reports it and leaves the widget undraggable,
because running the rest of the list would give a wrong value.

## Effect on evaluation

None. The evaluator reads no widget property, and
`tests/python/test_rigexec_viewport_widgets.py` checks that the example gives
the same joint and control frames with its payload arcs and without them.

**Keep the payloads loaded.** An unloaded payload unloads the prim that carries
it, and the evaluator requires every control that poses a joint to be loaded.
Unloading the payload on such a control makes the rig fail to compile with
`failed to prepare pose provider inputs`. This is true of any payload on a
posing control, not only one that brings widgets. Until it changes, a host
should hide widgets rather than unload them.

## Not decided

- Whether widgets may drive avars on a rig other than their own.
- How an op registers itself, and whether from C++, Python or both.
- Whether a host may add widgets of its own to a rig that has none.

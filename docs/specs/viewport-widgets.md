# Viewport widgets

A rig can bring its own viewport handles: rings on the joints, a curve through
a tail, a slider pinned to a corner. `RigExecWidget` prims describe each handle
as scene data on the stage, so a character's handles version, layer and ship
with its rig.

**Status: schema only.** No host draws or drags a widget yet, and
`RigExecWidgetAPI` on a control changes nothing in usdview. The types, their
registration, an example and a test of the example exist, so that a host can be
written against them. The ops below name what the first host should register.

## The composed stage is the contract

A host reads widgets from the composed stage and nowhere else. It does not ask
which layer or arc brought a prim, so these all give the same widget:

- a payload or a reference on a control
- a prim authored in place
- a flattened copy of the stage

What is not composed is not there. A prim behind an unloaded payload is not on
the composed stage, and unloading a payload also unloads the control that
carries it. If that control poses a joint, the rig is missing a control and does
not compile. This is intended, so a host that wants its widgets out of sight
hides them.

A `.rigexec` file is not stage data. It is a baked variation of the rig, and a
host does not look for widgets in it.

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

## Splitting a widget across files

This is about authoring, not about reading. A payload or reference can only
target prims inside its own root. USD drops a target that points outside it and
reports a composition error. Joints are normally outside, so a widget kept in
its own file is authored in two places that compose into one prim:

| In the widget's file | In the rig's USD layer |
| --- | --- |
| The widgets, their kind and `guide:` shape | `guide:source`, as an `over` on each widget |
| `rigExec:widget:drives`, as avars on the file's root prim | The avars themselves, with their `limits` |
| `rigExec:widget:callbacks` and the callback prims | The joints' connections to those avars |

USD remaps the file's root to whichever control brings it in, so
`</TailRings.avars:curl1>` becomes `</BallTail/Rig/Ball/Tail.avars:curl1>`. The
same file works on any control that has avars with those names. A widget authored
straight on the rig needs no split.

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

None. The evaluator reads no widget property.
`tests/python/test_rigexec_viewport_widgets.py` checks that the example gives
the same joint, control and geometry frames with its widgets and without them,
and that payloads, references and a flattened copy give the same widgets.

## Not decided

- Whether widgets may drive avars on a rig other than their own.
- How an op registers itself, and whether from C++, Python or both.
- Whether a host may add widgets of its own to a rig that has none.

# Badminton Pro 3D: development status (Phases 1 to 3)

## Run it
- PC: Godot 4.8, import `project.godot`, press F5.
- Android: unzip, import in the official Godot Editor app, press Play (untested on a phone).
- Tests: `godot --headless --path . --import`, then run `tests/test_court.gd` and `tests/test_player.gd` with `godot --headless --path . --fixed-fps 60 -s <file>`

## Controls
| Action | Keyboard | Gamepad | Touch |
|---|---|---|---|
| Move | WASD / arrows | Left stick | Joystick |
| Sprint | Shift | Right bumper | Hold Sprint |
| Jump | Space | A / Cross | Jump |
| Camera | C | Y / Triangle | Button |
| Menu | Esc | Start | Button |

## Added in Phase 3
- `scripts/player/player_controller.gd`: movement, jump, rotation, collision, states (ready, run, sprint, jump, land) with blended poses, racket in hand
- `scripts/ui/touch_controls.gd`: joystick, Jump, Sprint
- Gamepad stick bindings; hall floor is now solid; players stay on their own half
- Speeds, acceleration and jump strength are editable exported values

## Test results (Godot 4.8 stable, Linux, software GPU)
- Court 11/11, player 14/14 (input events were simulated)
- Screenshots checked: stance, racket, touch controls
- Not tested: real phone or gamepad, motion by eye, button taps, Android/Windows export

## Known limits
- No shuttlecock, hitting, rules or AI; the other figures stand still until Phase 7
- Stand-in character built from basic shapes; poses are code-driven, no swing animations yet
- No stamina, button repositioning, left-handed layout, follow camera or Bangla text yet
- One plain hall (no seats, crowd or scoreboard)

## Next
- Phase 4: custom shuttlecock flight (gravity and strong drag, terminal speed about 6.8 m/s), net and floor collisions, landing detection, tunable Resource, tests
- Then Phases 5 to 12 in the order of the master prompt

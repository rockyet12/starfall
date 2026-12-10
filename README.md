# Starfall

A tiny neon arcade built with Godot 4.7 and pure GDScript. You pilot a ship through a
falling meteor rain; survival buys you time, orbs buy you score, and three hits end the run.

The whole game is procedural: no sprites, no audio files, no external assets. Every shape is
drawn with `_draw()` and every effect is a tween or a `CPUParticles2D` created at runtime.

## Gameplay

- Meteors fall from the top of the screen at a rate that ramps with time.
- Cyan orbs spawn at random spots, live for seven seconds, then fade out.
- Surviving one second is worth 1 point; each orb is worth 25.
- Three hits end the run. After a hit you get 1.3 s of invulnerability and a screen shake.
- The best score is kept for the session; it is not written to disk.

## Controls

| Action | Keys |
| --- | --- |
| Move | Arrow keys or WASD |
| Start / restart | Space, Enter, or left click |

The ship accelerates toward the input direction and coasts to a stop, so moves feel weighty
instead of instant.

## Run it

```bash
# editor
godot --editor --path .

# straight into the game
godot --path .
```

## Architecture

The project is split by responsibility, not by file type. `main` owns the rules; every other
node owns only itself.

```
scenes/
  main.tscn      game director: run state, spawning, score, lives, difficulty
  player.tscn    Area2D: input, movement, collision reaction, ship rendering
  meteor.tscn    Area2D: falls, cleans itself up off-screen, shatters on impact
  orb.tscn       Area2D: pulses, expires on its own, plays its collection tween
  hud.tscn       CanvasLayer: labels and panels, built in code
scripts/
  main.gd  player.gd  meteor.gd  orb.gd  starfield.gd  hud.gd
tests/
  smoke_test.gd  headless end-to-end check of the run lifecycle
```

Data flows one way:

1. `player.gd` detects what it touched and emits `hit` or `orb_collected(points)`.
2. `main.gd` listens, mutates the run state, and calls `hud.set_values(...)`.
3. `hud.gd` only reads; it never queries the world or decides anything.

The HUD is a `CanvasLayer`, so it stays fixed while the world can shake. The shake works by
offsetting the `World` node, which leaves the HUD and its panels perfectly still.

### Design decisions

- **The director owns the rules.** Spawn rates, lives, scoring, and game-over live in
  `main.gd`. `meteor.gd` does not know what a life is; it just falls and shatters. This keeps
  the difficulty curve in one readable function (`_meteor_interval()`) instead of spread
  across entities.
- **Entities are disposable and self-cleaning.** Meteors free themselves off-screen and orbs
  free themselves after their lifetime. `main` never has to track or garbage-collect them,
  and the meteor cap (`MAX_METEORS`) is the only backpressure it needs.
- **No physics bodies.** Movement is plain position math and collisions are `Area2D`
  overlaps, which is cheaper and more predictable than rigid bodies for this kind of game.
- **No assets.** Procedural drawing means the repo is a few kilobytes of code, the art can be
  tuned by changing a color constant, and there is nothing to import or re-export.
- **No persistence.** A best score that resets with the session keeps the game a toy and the
  code free of file IO, save formats, and migration concerns.
- **Difficulty is a single curve.** Spawn interval goes from 0.9 s down to a 0.2 s floor
  (`0.9 - elapsed * 0.011`, clamped) and meteor speed scales up to 2.5x over 75 seconds.

## Testing

The smoke test boots the real main scene, starts a run, advances frames, forces a real
meteor collision through the physics server, and checks the game-over and restart paths:

```bash
godot --headless --path . --script res://tests/smoke_test.gd
```

It exits non-zero if any check fails, so it works as a CI gate.

## Shipping to Android

Godot exports Android apps and Play Store bundles (AAB) from the same project, which makes it
a reasonable starting point for a Play Store release:

1. Install the Android SDK/command-line tools and a JDK 17, then point
   *Editor Settings → Export → Android* at the SDK path.
2. Install the matching export templates (*Editor → Manage Export Templates*).
3. Create a release keystore and store it somewhere outside the repo — losing it means you
   can never update the app under the same listing.
4. *Project → Export → Android*, enable "Gradle build" and export an AAB.
5. Test the debug build on a physical device before uploading anything.
6. Create a Play Console account (one-time fee), fill in the store listing, and upload the
   first build to an internal testing track before going to production.

Keep the target API level current: Google raises the minimum for new releases every year, and
the Play Console warns you when the current target no longer qualifies.

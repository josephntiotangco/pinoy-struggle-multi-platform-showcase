<p align="center">
  <img src="media/wordmark.png" alt="PINOY STRUGGLE" width="360">
</p>

<p align="center">
  A chibi survival RPG about everyday life in the Philippines, for one or two players on one screen.
</p>

<p align="center">
  <strong>Demo coming March 2027</strong> · <a href="https://pinoy-struggle.jnt-side.quest">Play the browser arcade game</a> · <a href="https://github.com/josephntiotangco">Contact</a>
</p>

![Two heroes fighting a crowd of everyday problems](media/coop_fight.jpg)

You fight traffic, bills, floods and rising prices with a slipper, a jeepney horn and a tub of halo-halo. Every enemy is an object that stands for a real problem, never a person.

| | |
| --- | --- |
| **My role** | Solo developer: design, code and art direction |
| **Engine** | Godot 4.8, GDScript, Compatibility renderer |
| **Art** | Blender models, baked to 2D sprite sheets |
| **Players** | 1, or 2 on the same screen |
| **Languages** | English and Filipino |
| **Status** | In development. Demo planned for March 2027 |

This repository is the public showcase. The full game, with its source art, is in a private repository. I'm happy to walk through it on request.

## What is in the game

- **Nine story chapters**, each with its own arena and boss.
- **Six novelty attacks** that aim and fire by themselves. Each one evolves when it reaches level 5 and you hold its matching power-up.
- **A hero customizer**: a chibi Girl or Boy, with a choice of hair, eyes and lips. Looks never change stats.
- **Controller first**: every action fits one stick and a few buttons, and the prompts follow the controller in your hands.

![Both players choosing their heroes](media/customizer.jpg)

## From Blender to the game

The heroes and enemies are 3D models, but the game only draws 2D pictures of them. That keeps the look consistent and lets a crowd of up to 200 enemies stay cheap to draw.

```mermaid
flowchart LR
    A[Blender model<br>and animation] --> B[Bake script<br>renders every pose]
    B --> C[Sprite sheets<br>and a JSON map]
    C --> D[Validator<br>checks each file]
    D --> E[Godot stacks<br>the hero layers]
    E --> F[Shader adds<br>the chosen colours]
```

| Step | How it works |
| --- | --- |
| **Model** | One rig each for Girl and Boy, 2.4 heads tall. Both use the same bone names, so they can share animations. |
| **Bake** | One command renders every pose from 8 directions, with a fixed camera and light. Combat cells are 128×128 pixels. |
| **Layers** | Body, eyes, lips and hair are baked separately on the same grid, so one frame number plays all four. |
| **Colour** | Hair, eyes and lips are baked as shade only. A shader adds the colour, so a new colour needs no new sprite sheet. |
| **Check** | A script checks the finished files before the game may use them. A second one compares a new bake with the old one. |

The finished art is never edited by hand. To change a sprite, I change the model and bake again.

## Playing alone or together

| Rule | What happens |
| --- | --- |
| **Joining** | A second player joins in the lobby or between chapters, never in the middle of a fight. |
| **Camera** | One camera keeps both heroes in view and zooms out as they part. At the limit, a soft pull keeps them together. |
| **Difficulty** | With two players, enemies come in larger numbers (150%) and bosses have more health (160%). |
| **Level-ups** | Experience is shared. The fight pauses while each player picks one of three cards. |
| **Revive** | Stand close to a downed partner and hold the button for 2.5 seconds. They return with 40% health. |
| **Losing** | The chapter restarts only when everyone is down. |
| **Progress** | Each player has their own save profile. Clearing a chapter counts for everyone who joined, even a downed player. |
| **Lost controller** | The game pauses and waits for it to come back. |

![One player down while the partner fights on](media/coop_revive.jpg)

## Infinity Mode (planned)

Infinity Mode will be an endless fight for a high score. **It is not playable yet.** The unlock check and the score boards are built and tested.

| Playing | Opens when |
| --- | --- |
| Solo | Player 1 has cleared all nine chapters |
| Two players | **Both** players have cleared all nine. Until then, the game shows which chapters each player still needs. |

The game works this out from the cleared chapters every time, and never saves an "unlocked" flag. So the lock can't disagree with a player's real progress, and changing the rule later won't break anyone's save.

## Engineering notes

- **Data-driven balance.** Attacks, enemies, chapters and evolutions are in JSON files. A new evolution needs no code.
- **Safe saves.** Each save has a version number, a checksum and a backup. A damaged file is set aside and the backup is loaded.
- **Automatic checks** cover combat, story, saves, arenas, controls and text in both languages.
- **Built to move to other platforms.** Saves, input and button prompts each sit behind one script, so a new platform replaces a small part.

## Credits

Made by Joseph Nunag-Tiotangco, with AI assistance for code, art and text.

PINOY STRUGGLE is a work of satire. It shows no real people.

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
| **Art** | 2D cut-out heroes and 3D Blender models, all baked to 2D sprite sheets |
| **Players** | 1, or 2 on the same screen |
| **Languages** | English and Filipino |
| **Status** | In development. Demo planned for March 2027 |

This repository is the public showcase. The full game, with its source art, is in a private repository. I'm happy to walk through it on request.

## What is in the game

- **Nine story chapters**, each with its own arena and boss.
- **Ten attacks from everyday Filipino life**, and all of them aim by themselves. Each one evolves when it reaches level 5 and you hold its matching power-up.
  - **Seven on the attack button:** Hampas Arnis, Hagis Tsinelas, Buhos ng Tabo, Hagis Martilyo, Tapon Palakol, Panang Kawayan and Sampal ni Mama.
  - **Three that fire on their own:** Busina ng Jeepney, Sabog Halo-Halo and Amoy Bagoong.
- **Two chibi heroes**, the Girl and the Boy. They play the same, so the choice is only about looks.
- **Controller first**: every action fits one stick and a few buttons, and the prompts follow the controller in your hands.

![Two players choosing the Girl and the Boy](media/heroes.jpg)

## From Blender to the game

The heroes are 2D drawings, cut into parts and moved like paper puppets. The enemies and the places are 3D models. Blender turns both into 2D sprite sheets, so a crowd of up to 200 enemies stays cheap to draw.

```mermaid
flowchart LR
    A[Hero drawings<br>cut into parts] --> C[Blender bake<br>renders every pose]
    B[3D enemies<br>and places] --> C
    C --> D[Sprite sheets<br>and a JSON map]
    D --> E[Check<br>before use]
    E --> F[Godot<br>plays the frames]
```

| Step | How it works |
| --- | --- |
| **Heroes** | Each hero starts as one drawing seen from the front, back, left and right. The head, shirt, arms and legs are cut out and turn around their joints, so the drawn style stays the same in every pose. |
| **Enemies** | Each one is a 3D model of an everyday object with angry yellow eyes. All share the same camera, light and dark outline. |
| **Bake** | A script renders every pose into one sheet. Heroes in combat use cells of 128×128 pixels. |
| **Players** | Player 1 has an orange edge and a solid floor ring. Player 2 has a blue edge and a dashed ring. A label above each hero helps too, so colour is never the only difference. |
| **Check** | A script checks the enemy sheets before the game may use them. New hero pictures are compared with the original drawings. |

The finished sheets are never edited by hand. To change a sprite, I change the drawing or the model and bake again.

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

![Player 1 reviving a downed partner](media/coop_revive.jpg)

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

PINOY STRUGGLE is a work of satire about everyday problems. Its enemies are never people.

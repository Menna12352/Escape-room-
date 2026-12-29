# 🗝️ Escape Room

A pixel-art point-and-click escape room. The game logic is written in **Prolog** and runs right in your browser.

### ▶️ [Play the game](https://menna12352.github.io/Escape-room-/)

Works on laptop and mobile (landscape is best). No installation needed.

## 🎯 Goal

You are locked in a room. Find the **three pieces of the seal**, place them in the door in the right order, then find the key and escape.

## 🎮 How to play

- Click or tap objects in the room to inspect them.
- Select an item from the inventory, then tap where you want to use it.
- Read every clue carefully.
- **Music ON** starts the background music, **Restart** starts over.

## 🛠️ Built with

| Part | Technology |
|---|---|
| Game logic and rules | Prolog |
| Prolog in the browser | SWI-Prolog WASM |
| Interface | HTML, CSS, JavaScript |

The original desktop version was built with Python (Tkinter) and SWI-Prolog. This is its web version.

## 📁 Project structure

```
index.html   page layout and style
game.js      clicks, inventory and drawing
room1.pl     Prolog facts and rules
texts.js     clues and pop-up messages
assets/      images and music
```

## 💻 Run locally

```bash
python -m http.server 8000
```

Then open http://localhost:8000 (an internet connection is needed to load SWI-Prolog).

## 🧩 Who did what

| Part | By |
|---|---|
| Puzzle 1: the note and the floorboard | Nour Ahmed & Haneen Ayman |
| Puzzle 2: the chest, the clock and the mirror | Menna Naam & Menna Mohamed |
| Puzzle 3: the statue and the sphere | Abrar Alaa & Noura Bakr |
| Puzzle 4: the seal, the key and the door | Sara Mahmoud |

## 👥 Team

| Name | GitHub |
|---|---|
| Menna Mohamed | [Menna12352](https://github.com/Menna12352) |
| Menna Naam | — |
| Nour Ahmed | — |
| Haneen Ayman | — |
| Abrar Alaa | — |
| Noura Bakr | — |
| Sara Mahmoud | — |

**Course:** Logic Programming (AI313)

**Supervised by:** Eng. Youssef Ekramy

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

## 👩‍💻 About

A college team project for a Prolog course.

## 👥 Team

- Menna Mohamed – https://github.com/Menna12352
- 

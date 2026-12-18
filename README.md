# 2026-Godot-Project
The project that ran from August 2026 to December 2026! Be amazed.

Also see my [super cool portfolio site](https://gabriel-dev.neocities.org/)!

## IMPORTANT!
**YOU NEED TO SUPPLY YOUR OWN GODOTENGINE SOFTWARE TO VIEW THIS IN-PROJECT!** Get the relevant version [from the proper Godot page](https://godotengine.org/download/archive/4.7.1-stable/). Always check links before clicking!

## What this project's deal is:
I wanted to start practicing games development again, and wanted to actually share what I'm doing this time - by jumping straight into using Git via the terminal! I'm redoing all work from scratch, but I'm going ot see how much I can finalize by the end of the year.

---
## Changelog:
 - Cleaned **EVERYTHING** to do with script contents, script names, and scene names. Everything here is much easier to manage.
 - Started treating main.gd as a smaller changelog and introductory page so that programmers can navigate and study this project more intuitively.
 - Learned what comment tags are.
 - Built a functional and expandable save system from scratch.
 - Created menu music; Three new variant tracks for the main menu, save select, and options screens in the "main_menu.tscn" scene.
 - Built a dynamic audio manager to handle the new music I made in order to make transitions easier.
 - Fixed a few of navigation bugs while somehow introducing a ton of duplicate files in the "Scenes" folder.
 - Disabled the option menu's audio sliders until I'm ready to finish them in order to avoid hurting anyone's ears or speakers.

---
## Current plans:
 - Fix remaining bugs with menu design.
 - Note newly learned subjects somewhere - likely to be centralized on my portfolio site so that people don't need to open my project file for these. These will be in their own "Resources" webpage.
 - Start making actual gameplay and game design.

---
## Completed plans:
I'm starting super simple and will try to actually refine everything here. Here's the current priority queue:
 - (Complete 2026-08-25) Basic list/level selection functionality and refinement
 - (Complete 2026-09-??) Scrolling BG menu view (this should be able to move in any direction in 2D space)
 - (Abandoned) Pre-production study: Experiment and iterate with documentation to have at least three ideas on paper (or .pdf document -- something OUTSIDE of the working game engine in this context), and to have them executed and testable on their own before this step gets considered completed. (Real life circumstances made this take too long; I may as well had moved over to figuring out how to make menus in Godot.)
 - (Complete 2026-12-17) Make at least one fully functional (UI/UX) Sonic Mania style menu (this was trimmed down, real-life responsibilities were too taxing and I'd like to move on actual technical games development work asap). I still made Blender/Inkscape assets, music, and a functioning saves system alongside an audio manager, with a big cleanup included before pushing.

---
## Project feats:
 - Made a custom save system that allows saving any desired setting. Allows groups of settings to be saved in a compartmentalized fashion. I didn't intend for this style to be used at the time of writing, but it was a nice-enough side-effect of my current method that it's going to stay in the project from now on.
 - Implemented two different styles of code-only animating with a bounce effect, and a positional ease effect.
 - Learned audio bus and volume levels management. This one was fairly basic, but still notable enough to go in this README. At time of writing, this should be viewable on the dynamic audio manager "Node" in the "main_menu.gd" scene.

---
## Happy gaming!

Last modified: Fri Dec 18 10:33:41 AM EST 2026; UNIX timestamp: 1797608021
printf "Last modified: $(date); UNIX timestamp: $(date +%s)" | wl-copy

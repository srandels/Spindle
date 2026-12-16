# Woven relief: a cloth you could feel

15 December 2026. Asked for by the owner: tapestries that feel "more tactile, 3d, and thread like", with raised textures and fraying. The owner chose the woven look from three renders and asked for slightly fewer loose threads. Approved the same day, with relief in the Gallery's thumbnails, and with memory to be kept in hand.

## What it is

The same cloth, drawn as thread with thickness. The ground is a flat over-and-under weave. Everything that is not ground stands up from it, catches a light from the upper left and throws a small shadow. Here and there a thread has come loose.

It must still look like something this loom made. Nothing in it is needlework laid on afterwards.

## Approaches

1. **Embroidered.** Stitches turn to follow each shape. The most dramatic, but it is sewing, not weaving; wide shapes fan into starbursts; and a stitch spans several picks, so it fights the growing edge.
2. **Woven** (chosen). Raised threads lie along their own pick, as in brocade, with outlines and thin lines wrapped as cord, as in soumak. Calmer, closer to the drawn art, and most of it belongs to one pick.
3. **Woven, with arms and borders wrapped.** Brings back some drama at the cost of the growing edge. Can be added later.

## What changes, and what does not

- The change is in the app's drawing (`Spindle/Frieze/`), with small changes where it is used: the session looks 20 picks ahead, and the Gallery makes and keeps its own pictures. The weaver, the packs, the art, the `Cloth` encoding, saved tapestries and fingerprints do not. Old cloths and gifts take on the new look.
- The relief is worked out from the grid of thread colours. Contributors draw nothing extra.
- One look for all three traditions, with no setting for each **(call)**.

## The look

- **Ground:** plain weave, with faint streaks where the dye lot changes.
- **Raised threads:** floats of up to six threads along the pick, tied down at staggered places, higher in the middle of a wide shape.
- **Lines one or two threads wide**, the running thread among them: a twisted cord that follows the line. A cord also edges a shape where it meets the ground.
- **Gaps one thread wide stay open.** Raised thread never covers them, and shadow in them is lighter: folds, eyes and flecks depend on it.
- **Sheen:** more on dark thread than pale, or its rows are lost.
- **Loose threads:** about 6 for every 1,000 threads on an edge, with finer fuzz between. Never on small details.
- **No worn or missing patches.** Tried, and they read as mistakes in the art. The one kept mistake and the hidden details must stay the only oddities.

## Every cloth its own

Every variation (thread tone, dye streaks, where floats are tied, loose threads) comes from the cloth's seed, the pick and the place across. So:

- the same tapestry always has the same loose threads, in the Gallery, after scrolling, and on a phone it was given to;
- another night's weaving has others;
- it never depends on where a tile begins.

What a thread looks like may depend only on threads near it, within a fixed reach, so that a tile can be drawn from its own picks and a margin on either side.

## How it is drawn

Finished tiles are drawn once and kept, as now, with the relief and its light in the picture. The shader goes on adding ripple, breath and candlelight.

The growing edge: what a thread looks like depends on picks not woven yet, so the loom weaves a copy of itself 20 picks on and the relief is drawn from that. Each pick arrives in its final form and nothing settles afterwards. The copy is never shown past the edge, and never saved.

Also drawn this way: the frieze layout, where picks are columns and the floats run down; firelight, with its own colours; and the picture from "Give a copy", which becomes a JPEG because raised thread makes a PNG many times larger.

**Gallery thumbnails** too. A cell on an iPhone is about 2 pixels a thread, and the relief shows. A cell's picture is made when the cell is first seen, away from the main thread, and kept as a JPEG of about 0.25 MB in the system's cache folder. It can always be made again, so it is no part of the saved tapestry and the system may clear it. Until it is ready the cell shows the flat picture already stored with the cloth.

## Memory

- Only cloth near the screen is held: at most 64 MB of tiles, and only what is on screen after a memory warning or once the app is in the background.
- Drawing needs at most 16 MB to work in, in bands, with at most two tiles drawn at once.
- The Gallery holds at most 40 MB of decoded pictures, however many tapestries there are, and reads only cells on screen.
- Cloth not ready when it comes into view is shown flat and then changed for the relief. Scrolling never waits.

## Must hold

- Scrolling and weaving are no less smooth, and battery use is no worse in kind. Not yet measured on a phone. If a tile is too slow there, it is drawn on the GPU.
- Candlelight comes through the gaps between threads of the flat grid. It must be looked at again over raised thread, and the limit of 6% on what it adds still holds.
- Reduce Motion: the edge arrives in whole picks.

## Tests

- A stretch of cloth drawn as part of two different tiles is the same picture.
- The same seed gives the same picture, and another seed a different one.
- A one-thread gap keeps the colour of the ground.
- A cloth woven pick by pick ends as the same picture as one drawn at once.
- For the owner, on the device checklist: the look in hand, the growing edge, firelight, smoothness and battery.

## Not in this

Wrapped arms and borders, a setting for each tradition, light that moves as the phone tilts.

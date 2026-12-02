# Exercises – Answer Sheet

### LIST OF EXERCISES

**Student name:** Jessica Middleton

**Date:** _submission date_

The exercises count for 5% of the final grade (results 2% + reflection 3%). Completing the other track as well gives a bonus of +2%.

## How to fill in this sheet

1. Choose **one** track and tick it below.
2. For each exercise in your track, give:
   - **Result:** one or two screenshots, an output file or a link that shows the exercise works.
   - **Reflection:** about half a page that answers the three questions.
3. Put your screenshots and output files in [`figures/track-a/`](figures/track-a/) or [`figures/track-b/`](figures/track-b/) and link or embed them with relative paths, e.g. `![Exercise 1](figures/track-a/ex1_result.png)`.
4. For the bonus, also fill in the section of the other track. Delete the section of a track you did not do.

## Chosen track

- [ ] **Track A – no programming:** the 5 initial exercises
- [ ] **Track B – advanced (programming needed):** cross-domain digital twin and sensor data integration
- [ ] **Bonus:** I completed both tracks

---

## Track A – no programming

### Exercise A1: Visualizing Existing Data

**Result**

![Exercise A1 result](figures/track-a/a1_result.png)

_Optional: link to an output file or online result._

**Reflection**

- **What did you do?**
I built a simple 3D base model of the University of Twente campus from two open Dutch datasets. For the terrain, I downloaded the AHN3 Digital Surface Model (GeoTIFF, 0.5 m, map sheet 34FN2) from the AHN data room and edited it in TerreSculptor. I imported the GeoTIFF, set the XZ and Y spacing to match the real dimensions, inverted the heights (TerreSculptor reads AHN's black and white the wrong way round), cropped the tile to the campus, scaled the height, resampled it, and exported it as a 16-bit grayscale PNG heightmap. For the buildings, I downloaded two 3DBAG tiles as OBJ at LoD2.2 and combined them in Blender. I joined the tiles, moved the model from Dutch RD New coordinates to the origin, reset the rotation so north points north, separated the buildings by loose parts and exported the result as one OBJ.

- **What did you struggle with, and how did you solve it?**
My first struggle came before the exercise itself, meaning that I ran out of storage on my computer haha. The AHN tile and the 3DBAG LoD2.2 models are large, and the software needs space too, so I had to free up space and reconfigure my setup before I could start. This took time, but it means my computer is now ready for the heavier data and software later in the course. Within the exercise, my main difficulty was the interfaces, especially controlling the camera in Blender. Orbiting, panning and framing the model so that it was clearly visible for a screenshot took some trial and error. I solved this by using View -> Frame Selected and the navigation gizmo, and by adjusting the view until the whole campus was in frame. Overall, for this introductory exercise, I found both TerreSculptor and Blender fairly intuitive, and the tutorial steps were clear enough to follow without major problems. Finally, when attempting to upload my screenshot of this final .obj file, I timed it perfectly when there was a GitHub database issue that made it impossible to commit the screenshot png at that specific time. Frustrating, but overall an easy fix to simply upload it at a later date. Fortunately, I was able to commit this message despite the outage :)
  
- **How useful is it for your own digital twin? Will you use it in your final?**
Yes, partly. AHN and 3DBAG are open, free and cover the whole Netherlands, so they are a realistic data base for my area of interest. Having each building as a separate object means I can later link attributes or sensor data to individual buildings. However, for my final I want to keep the real-world coordinates, so I will probably use the 3DBAG data in a georeferenced format (CityJSON or 3D Tiles) rather than recentring it in Blender. The AHN heightmap is useful as a terrain base if I visualise in a game engine such as Unreal or Twinmotion.

### Exercise A2: QGIS to Blender

**Result**

![Exercise A2 result](figures/track-a/a2_result.png)

_Optional: link to an output file or online result._

**Reflection**

- **What did you do?**
  _Your answer here._
- **What did you struggle with, and how did you solve it?**
  _Your answer here._
- **How useful is it for your own digital twin? Will you use it in your final?**
  _Your answer here._

### Exercise A3: 3D Building in Blender

**Result**

![Exercise A3 result](figures/track-a/a3_result.png)

_Optional: link to an output file or online result._

**Reflection**

- **What did you do?**
  _Your answer here._
- **What did you struggle with, and how did you solve it?**
  _Your answer here._
- **How useful is it for your own digital twin? Will you use it in your final?**
  _Your answer here._

### Exercise A4: OSM to 3D Model

**Result**

![Exercise A4 result](figures/track-a/a4_result.png)

_Optional: link to an output file or online result._

**Reflection**

- **What did you do?**
  _Your answer here._
- **What did you struggle with, and how did you solve it?**
  _Your answer here._
- **How useful is it for your own digital twin? Will you use it in your final?**
  _Your answer here._

### Exercise A5: TwinMotion

**Result**

![Exercise A5 result](figures/track-a/a5_result.png)

_Optional: link to an output file or online result._

**Reflection**

- **What did you do?**
  _Your answer here._
- **What did you struggle with, and how did you solve it?**
  _Your answer here._
- **How useful is it for your own digital twin? Will you use it in your final?**
  _Your answer here._

---

## Track B – advanced

### Exercise B1: Cross-domain digital twin

**Result**

![Exercise B1 result](figures/track-b/b1_result.png)

_Optional: link to your code, an output file or an online result._

**Reflection**

- **What did you do?**
  _Your answer here._
- **What did you struggle with, and how did you solve it?**
  _Your answer here._
- **How useful is it for your own digital twin? Will you use it in your final?**
  _Your answer here._

### Exercise B2: Sensor data integration

**Result**

![Exercise B2 result](figures/track-b/b2_result.png)

_Optional: link to your code, an output file or an online result._

**Reflection**

- **What did you do?**
  _Your answer here._
- **What did you struggle with, and how did you solve it?**
  _Your answer here._
- **How useful is it for your own digital twin? Will you use it in your final?**
  _Your answer here._

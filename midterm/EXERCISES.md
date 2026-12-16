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

Output file: [A1.fbx](figures/track-a/A1.fbx)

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

I built upon this file for Exercise 3, and forgot to attach the original prior to beginning the exercise. I apologize for being unable to show my final output file for this section.

**Reflection**

- **What did you do?**
I designed a new building plot on the University of Twente campus in QGIS and brought it into Blender. In QGIS, I set up a project in RD New (EPSG:28992) with the Bessel 1841 ellipsoid and added OpenStreetMap as a background map. I then drew a new polygon on the empty grass plot north of the Horst complex. I used a negative buffer to create an inner courtyard of water, used the Difference tool to cut it out of the building footprint, and drew an extra polygon to connect the courtyard to the existing water south of the parking area. I exported the building and water layers as shapefiles. In Blender, I installed the BlenderGIS add-on, imported both shapefiles, merged the water vertices so the two water bodies became one shape, and removed the inner faces of the building so that only the outer ring stayed filled. I then used Knife Project to show where the water passes under the building, and added an OpenStreetMap image underneath as a reference.

- **What did you struggle with, and how did you solve it?**
The QGIS part went smoothly, but Blender was a lot harder this time. Unlike in Exercise A1, where I only used a few basic tools, this exercise required much more of the software. Installing the BlenderGIS add-on crashed Blender several times. Restarting my laptop fixed it, and after that the add-on worked. I also struggled to find my way around the software in general. The edit modes, the many keyboard shortcuts, and tools like Knife Project are not very intuitive when you are new to them, and steps such as selecting the right object in the right order took several tries. Compared with software like SketchUp, Blender felt noticeably less stable and less user-friendly. I am not sure yet whether this is because of my inexperience or the software version I am using, combined with a third-party add-on. I am hopeful that after completing Exercise A3, Blender will seem significantly less buggy, simply because I'll have an increased understanding of its functionality and utility options.

- **How useful is it for your own digital twin? Will you use it in your final?**
The QGIS part is very useful, and I always have fun when using the application. Creating, editing and exporting georeferenced features in the correct national coordinate system is something I will need for any digital twin, for example to draw a planned intervention or an area of interest. The Blender part is less likely to be part of my final. This exercise showed me that modelling by hand in Blender takes a lot of time to learn. For my final, I will probably use tools that keep the data georeferenced, such as QGIS together with SketchUp or another more familiar modelling tool, and use Blender only if these pathways fail me.

### Exercise A3: 3D Building in Blender

**Result**

![Exercise A3 result – front](figures/track-a/A3_front.png)
![Exercise A3 result – back](figures/track-a/A3_backside.png)

Output file: [A3_building.fbx](figures/track-a/A3_building.fbx)

**Reflection**

* **What did you do?** I started from the 2D building footprint I made in the QGIS to Blender exercise and turned it into a 3D building. I extruded the footprint up in 4 m steps (one per floor), made some parts higher than others, and opened the inner courtyard. Then I cut the walls into a grid, gave each grid cell a frame material, inset the cells individually to make windows with a glass material, and pushed the glass back a little to give the facade depth. I left narrow concrete strips at the corners, added a green roof, a door and a small entrance canopy, checked that all faces point outward, ran Smart UV Project, merged doubled vertices and exported the building as FBX (X forward, Z up).

* **What did you struggle with, and how did you solve it?** The windows were the hardest part. Because I built the building in two extrusions (ground floor first, then the upper floors), each wall consisted of two faces on top of each other. When I subdivided the walls, the cuts only went through the upper part, so the ground floor stayed one big face with dozens of loose vertices and no lines, which made the view look broken. Some roof faces were also pointing downward, and the mesh had doubled vertices. I used an AI assistant (Claude) to find the cause: it inspected my .blend file and explained that the ground floor faces were n-gons. It then fixed the geometry and finished the windows with a script, using the same steps as the tutorial (subdivide, inset with "Individual", recessed glass, normals check, merge by distance, UV unwrap). I checked the result in Blender. The lesson for me is to dissolve the edge between stacked faces (or extrude all floors from one face) before subdividing, and to merge doubles often.

* **How useful is it for your own digital twin? Will you use it in your final?** Partly. My twin is about heat stress in Enschede city center and uses LoD2.2 buildings from 3DBAG, so I will not model full facades with windows. This level of detail answers no question for my users and would slow down the web viewer. But I will use Blender in my final to make simple 3D trees and shade sails as glTF models for my greening scenarios, and to render before/after images for the presentation. This exercise taught me the basics I need for that: clean geometry, materials, face orientation and exporting. Earlier exercises expressed a bit of discontent with Blender as a software - I've come to warm up to it and am excited to learn more.

### Exercise A4: OSM to 3D Model

**Result**

![Buffered road network in QGIS](figures/track-a/a4_qgis_map.png)
![3D road network in Blender, with my A3 building](figures/track-a/a4_result.png)

Output file: [road_network.fbx](figures/track-a/a4.fbx)

**Reflection**

- **What did you do?**
I set up a QGIS project in RD New (Bessel 1841 ellipsoid), drew a boundary polygon around the University of Twente campus and downloaded OpenStreetMap data inside it with the QuickOSM plugin. From the land-use layer I selected parking and bicycle parking with an expression and saved them as a separate layer. I then downloaded the roads (key "highway"), clipped them to my boundary and gave each road type its own width with a buffer with flat end caps: about 9 m for the primary road (Hengelosestraat), 5–6.5 m for local and tertiary roads, 3–3.5 m for service roads and cycleways and 2 m for footpaths. This gave ten layers plus parking, saved as shapefiles in RD New. In Blender I imported the layers, extruded them 0.3 m to give the network thickness, ran Smart UV Project, recalculated the normals and exported everything as FBX (X forward, Z up). I used the same map origin as my building from exercise A3, so both models line up.
- **What did you struggle with, and how did you solve it?**
Getting the right road data took several tries. QuickOSM returns more than one line layer, and I accidentally kept the route relations (hiking, bus and train routes) instead of the actual roads, so the attributes I needed (highway, maxspeed) were missing. When I downloaded the roads again, my shapefile exports came out empty, and the OSM data has more than 255 fields, which a shapefile cannot store. The export failed and also lost the highway field. Eventually, I took a break and came back to the project, and realized my error. This assignment wasn't particularly difficult, I just learned that I need to be a bit more patient so that I properly read instructions. 
- **How useful is it for your own digital twin? Will you use it in your final?**
Yes, partly. My twin is about heat stress in Enschede city center, and streets are one of its two key objects. I measure heat per street segment and shade on sidewalks. The workflow of downloading OSM data, filtering it with expressions, clipping and buffering in RD New is exactly what I need, although for the final I will mainly use the official BGT road and sidewalk polygons from PDOK, which already have real widths. 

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

![B1_villa.png](figures/track-b/B1_villa.png)

- FXB File: [B1_villa.fxb](figures/track-b/B1_villa.fxb)
- KMZ File: [B1_villa.kmz](figures/track-b/B1_villa.kmz)
- Ruby Script: [B1_build_villa.rb](figures/track-b/B1_build_villa.rb)



**Reflection**

- **What did you do?**
  
I turned two 2D Dutch floor plans, the *Souterrain* (half-sunk basement) and the *Hoofdverdieping* (main floor), into a 3D model of a villa in SketchUp. The plans had no scale bar and no heights, so my first step was to load the two provided images into SketchUp and measure side lengths in order to gain measurable data. I traced the thick wall lines, found the outer walls in pixel coordinates, and worked out the scale from the room areas on the plans. This gave a building of 19.7 × 16.4 m, at about 24 pixels per meter (googled conversion factor). The curved bays (a full oval on the main floor and a half-round bay in the souterrain) were fitted with an ellipse and drawn as short straight segments.

However, I stuggled with the monotony of hand grawing everything. I enjoy code and have introductory exposure to Ruby. After accidentally discovering the possibility to use Ruby scripts within SketchUp, I binged some tutorials. I wrote a Ruby script that runs in SketchUp's Ruby Console. Each element is a 2D outline plus a bottom and top height. The script draws the outline as a face and uses Push/Pull to raise it, which is the same logic as the manual tools but exact and repeatable. Each floor sits in its own group and tag, so the souterrain and the main floor stay separate 3D volumes. This is the core idea of a 3D cadastre: on a 2D parcel map both floors fall on the same land, but in 3D each one can be shown, hidden, or registered as its own space. The script also creates four scenes (two plans, an elevation and a 3D view), saves the model, and builds an A3 LayOut sheet that it exports to PDF. Finally, I placed the model with Add Location and exported it as KMZ to view it in Google Earth.

- **What did you struggle with, and how did you solve it?**
  
I don't have architecture training, so reading the floor plans and turning them into a 3D building (via Ruby) took a good part of the semester, which I worked on in tandem with the A-track exercises. Because of this tandem work style, I'm a bit delayed in uploading the official reflection. I started by modeling in the SketchUp interface by hand, but drawing every wall, opening, and floor one line and one Push/Pull at a time was slow and repetitive, and though I was hoping having 3D ArcGIS Pro experience would transfer, I ended up running into many geometry issues. To get past this, I switched to scripting the model in Ruby. I had only an introduction to Ruby in my undergrad several years ago, so I had to relearn the basics (arrays, loops, and methods) and learn SketchUp's Ruby API, such as how faces, groups, and tags work and why lengths need .m to be read as meters. It took substantial time, but once the logic worked, every element followed the same pattern, and fixing a value meant changing one number instead of redrawing. This was so exciting to work on!

The plans also had no scale bar and no heights. I worked out the scale from the room areas and checked it by measuring a room with the Tape Measure and comparing it to the area on the plan. For the heights, I used typical values for a Dutch souterrain villa (souterrain floor at −1.20 m, main floor at +1.70 m, eaves at +5.20 m - found by Google searching) and marked them as assumptions in both the code and the sheet. The traced curved walls came out broken, so I fitted an ellipse to them and redrew each one as short segments. When I first ran the script, the Ruby Console gave a LoadError, because Ruby reads the backslashes in a Windows path as special characters; writing the path with forward slashes fixed it. Finally, I ran into the issue that LayOut can only place views from a saved .skp file, so the script saves the model before it builds the sheet. Drawings to scale also need parallel projection, which I set in each plan and elevation scene.

Though I ran into many issues while scripting, it has made the process of Exercise B2 exponentially faster as my mind is already tuned into code logic. While this code and received errors were debugged with assistance from Claude, my code is original code that I developed throughout the semester. 

- **How useful is it for your own digital twin? Will you use it in your final?**
  
My final twin is about heat stress in Enschede city center. It will work at street and building level with PostGIS, QGIS, and CesiumJS rather than with detailed building interiors, so I won't use SketchUp itself in the final. However, this exercise will aid this upcoming project in several ways. For example, keeping data separate per volume or floor fits how I want to link older residents to the buildings they live in on hot streets. Building geometry with a script instead of by hand makes the model reproducible and easy to update when the data changes. And being clear about assumed values, like the heights here, matters just as much when my twin estimates things such as shade or green-roof potential. This exercise reaffirmed my love for coding, and I plan to code wherever possible for my final project. 

### Exercise B2: Sensor data integration

**Result**

https://github.com/user-attachments/assets/9d3fec80-df29-4fb0-af0f-5399ade50d0e

**Reflection**

- **What did you do?**
I connected a pre-trained machine learning model to an interactive user interface in Unreal Engine 5.9. The model is a random forest that predicts land surface temperature (LST) from nine variables. First, I installed the Python modules the model needs (numpy, scikit-learn, and joblib) into Unreal's own Python 3.13 and enabled the Python Editor Script Plugin. I then built an Editor Utility Widget called Temperature with four text boxes for land use, patch density (PD), NDVI, and population, plus two buttons. The *Import Model* button runs a Python command that loads the model, and the *New Temperature* button builds a Python statement from the user's inputs with an Append node. It sends that statement to the model and prints the predicted temperature on screen. A separate Actor blueprint (Temperature-Widget) creates the widget at the start of Play, adds it to the viewport, and turns on the mouse cursor and click events so the user can interact with it. For example, land use 1, PD 0.3, NDVI 0.88, and population 57 gave a predicted temperature of about 20.3 °C, while lowering NDVI to 0.22 (with population 55) raised it to about 21.5 °C, so less vegetation led to a warmer prediction, as expected.

- **What did you struggle with, and how did you solve it?**
The handout was written for Unreal Engine 4, so many menus, node names, and widget names did not match UE 5.9, and I spent much of my time finding their new equivalents. Installing the Python modules failed at first because misunderstood my installation pathway. I learned that it must follow the full path to Unreal's own `python.exe`, which in my version sits in an extra `3.13` folder. The handout's test line `import scikit-learn` also gave a SyntaxError, because the module has to be imported as `sklearn`. In the interface, I accidentally created my input fields as Text Blocks - not the requested Text BOX - which only display text and have no *On Text Changed* event, so I replaced them with editable text boxes. The hardest problem was the model itself. It had been saved with scikit-learn 1.2.1, which cannot be installed on Unreal's Python 3.13, while newer versions could not read its decision trees. Downgrading to scikit-learn 1.5.2 got further, but the trees were still missing a field (`missing_go_to_left`) that newer versions expect. I solved this with a one-time conversion python script that rebuilds each tree in the new format and saves a fixed copy of the model, which then loaded and predicted correctly. I was able to downgrade scikit-learn independently, as I have prior experience with the package. However, I needed assistance from Claude in order to debugg and situate the final conversion script.

- **How useful is it for your own digital twin? Will you use it in your final?**
This exercise is directly relevant, because my final twin is about heat stress in Enschede city center, and this model predicts surface temperature from NDVI, land use, and population. The idea of putting a trained model behind a simple interface, so a user can change vegetation or land use and immediately see the effect on temperature, is exactly the kind of scenario question my municipality users want to answer (for example, "how much cooler would this street be with more green?"). I will not use Unreal Engine itself in my final, since my pipeline is built on PostGIS, pygeoapi, and CesiumJS and is meant to run in a web browser. However, I plan to reuse the approach that a Python model that takes user inputs and returns a prediction, served from my backend and shown in the Cesium interface. This exercise also taught me to record which library versions a model was trained with, since a version mismatch was the biggest obstacle here and would break a real digital twin in the same way. The code debugging skills will be immense assets for this project.

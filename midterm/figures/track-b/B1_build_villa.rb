# =============================================================================
#  Exercise B1 - 3D cadastre: villa with souterrain (basement) and main floor
#  Course: 3D Digital Twins (ITC, University of Twente)   Author: Jessica Middleton
#  Tool:   SketchUp (Ruby API) - the model is built natively inside SketchUp
# =============================================================================
#
#  HOW TO RUN
#    Extensions > Developer > Ruby Console, then type (use forward slashes):
#      load "C:/Users/jesmi/OneDrive/Desktop/3D-Dig-Twins/Exercises_Midterm/06_/B1_build_villa.rb"
#    The script then (1) builds the model, (2) adds 4 scenes, (3) saves
#    B1_villa.skp, and (4) creates the LayOut sheet B1_villa.layout and
#    exports B1_villa.pdf - all in the same folder as this .rb file.
#    Run it in a NEW, empty model (running it twice makes two villas).
#    Needs SketchUp Pro / trial on desktop (the LayOut API is not in the web version).
#
#  MY APPROACH
#    1. Source data: the two Dutch floor plans (Hoofdverdieping = main floor,
#       Souterrain = basement), as scanned images.
#
#    2. Where the coordinates in DATA come from:
#       a) Walls are the thick black lines on the plans. I kept only the dark
#          pixels and removed thin lines (text, dimension lines, door swings),
#          so only the walls were left.
#       b) I found the outer walls in pixel coordinates from the long runs of
#          dark pixels:  souterrain x 36-523 px, y 42-448 px
#                        main floor x 41-516 px, y 33-427 px
#       c) Scale: the plans have no scale bar, so I used the building width
#          of 19.7 m (derived from the room areas written on the plans):
#            souterrain  (523 - 36) px / 19.7 m = 24.7 px per meter
#            main floor  (516 - 41) px / 19.7 m = 24.1 px per meter
#       d) Every corner was converted from pixels to meters:
#            x = (pixel_x - left_wall_px) / px_per_m
#            y = (bottom_wall_px - pixel_y) / px_per_m   (flipped: north = +y)
#          so the origin (0,0) is the south-west corner of the building.
#       e) Curved walls: the traced curve was too broken to use, so I fitted an
#          ellipse to its pixels and redrew it as many short straight segments.
#          Points with a NEGATIVE y are the bays sticking out past the south
#          wall (y = 0). Souterrain bay: centre x = 9.81 m, 1.94 m deep (half
#          round). Main floor bay: full oval, about 5.1 x 6.9 m.
#       f) Straight walls were simplified (bumps under 2 cm dropped), and the
#          0.30 m exterior wall ring was drawn as a clean rectangle.
#       Check: measuring a room with the Tape Measure and comparing it with the
#       area written on the plan confirms the scale.
#
#    3. Every building element is described the same way: a 2D footprint plus
#       a bottom height (z0) and a top height (z1). The script draws the
#       footprint as a face at z0 and uses Push/Pull to extrude it up to z1 -
#       the same steps as the Rectangle/Line and Push/Pull tools by hand, but
#       repeatable and exact.
#
#    4. Heights are NOT shown on the plans, so I used typical values for a
#       Dutch villa with a souterrain (half-sunk basement):
#         souterrain floor slab   -1.50 to -1.20 m
#         souterrain walls        -1.20 to +1.40 m  (half below ground level)
#         main floor slab         +1.40 to +1.70 m
#         main floor walls        +1.70 to +4.90 m
#         roof slab               +4.90 to +5.20 m  (eaves)
#         hipped roof             +5.20 m up to the ridge (35 degree pitch)
#       Window sizes and spacing are standard values spaced evenly along the
#       walls, and the souterrain side door position is assumed.
#
#    5. 3D cadastre logic: each floor is a separate group on its own tag
#       (layer). This keeps the two stacked volumes apart, so each floor can
#       be shown, hidden or registered as its own 3D space - something a 2D
#       parcel map cannot show. The tags are also used for the plan views in
#       LayOut (hide the other floors in each viewport).
# =============================================================================

# --- Setup -------------------------------------------------------------------
model = Sketchup.active_model
model.start_operation('B1 villa', true)   # start one undo step for everything
ents = model.active_entities

# Set the model to meters (decimal, 3 decimals), so Entity Info, the Tape
# Measure and dimensions all show meters - matching the values in this script.
units = model.options['UnitsOptions']
units['LengthFormat'] = 0        # 0 = decimal
units['LengthUnit']   = 4        # 4 = meters
units['LengthPrecision'] = 3     # 0.001 m

# Materials (RGB colours) so the floors, roof, glass and doors are easy to tell apart.
COLORS = {'Brick'=>[128,62,41],'Concrete'=>[180,180,175],'Roof tiles'=>[56,56,64],'Glass'=>[60,90,120],'Door'=>[77,46,26]}
mats = {}
COLORS.each { |n,c| m = model.materials[n] || model.materials.add(n); m.color = Sketchup::Color.new(*c); mats[n] = m }
mats['Glass'].alpha = 0.5                 # semi-transparent glass

# All numbers in this script are meters. The SketchUp Ruby API always stores
# lengths internally in inches, whatever the display unit, so .m tells SketchUp
# "this number is in meters" (e.g. 1.7.m = 1.70 m).
pt = lambda { |x,y,z| Geom::Point3d.new(x.m, y.m, z.m) }

groups = {}   # one parent group per tag (Souterrain, Main floor, Roof, Windows and doors)
failed = 0    # counts any footprint SketchUp could not turn into a face

# --- Building elements -------------------------------------------------------
# Each row:  [ name, tag, footprints, z0 (bottom, m), z1 (top, m), material ]
# footprints = list of [outer_outline, [holes]] ; every outline is a list of [x, y] in meters.
# Holes are used where a wall outline encloses rooms (the exterior wall ring).
DATA = [
  # Floors, walls and roof slab (the stacked 3D volumes)
  ['Souterrain floor slab', 'Souterrain', [[[[12.276,-0.253],[12.165,-0.624],[11.964,-0.971],[11.783,-1.182],[11.45,-1.46],[11.053,-1.682],[10.609,-1.839],[10.295,-1.904],[9.81,-1.942],[9.324,-1.904],[8.858,-1.794],[8.427,-1.614],[8.05,-1.373],[7.741,-1.079],[7.511,-0.743],[7.37,-0.379],[7.322,0.0],[0.0,0.0],[0.0,16.4],[19.7,16.4],[19.7,0.0],[12.297,0.0]],[]]], -1.5, -1.2, 'Concrete'],
  ['Souterrain walls', 'Souterrain', [[[[3.722,4.733],[3.681,4.773],[2.508,4.773],[2.346,4.733],[2.306,4.895],[5.016,4.935],[5.016,4.773],[3.964,4.773],[3.924,4.733],[3.964,0.364],[3.802,0.364],[3.762,0.688]],[]],[[[0.324,4.733],[0.324,4.895],[1.335,4.895],[1.335,4.773],[1.294,4.733]],[]],[[[1.254,6.108],[1.294,5.946],[0.324,5.946],[0.324,6.108]],[]],[[[2.265,5.946],[2.306,6.108],[4.935,6.149],[4.976,6.513],[4.935,6.553],[4.935,7.2],[5.016,7.2],[5.016,6.23],[5.097,6.149],[6.27,6.149],[6.31,6.189],[7.12,6.189],[7.16,6.23],[7.16,9.668],[7.12,9.708],[6.068,9.708],[6.027,10.275],[6.149,10.275],[6.149,9.992],[6.23,9.911],[7.403,9.911],[7.362,8.535],[7.403,8.495],[9.102,8.495],[9.102,8.374],[7.403,8.374],[7.362,8.333],[7.362,5.987],[7.281,5.946],[7.12,5.987],[3.277,5.987],[3.236,5.946]],[]],[[[4.895,9.708],[2.346,9.668],[2.346,9.87],[2.427,9.911],[5.016,9.911],[5.056,9.87],[5.016,8.859],[5.056,8.818],[5.056,7.726],[4.935,7.767],[4.935,9.668]],[]],[[[1.294,11.529],[1.294,11.367],[0.324,11.367],[0.324,11.529]],[]],[[[2.265,11.569],[4.976,11.569],[4.935,11.407],[2.225,11.407]],[]],[[[7.322,16.1],[7.322,14.482],[7.16,14.482],[7.16,16.1]],[]],[[[12.041,-0.859],[11.68,-1.28],[11.324,-1.54],[11.053,-1.682],[10.453,-1.876],[9.972,-1.938],[9.647,-1.938],[9.166,-1.876],[8.709,-1.741],[8.295,-1.54],[8.05,-1.373],[7.741,-1.079],[7.511,-0.743],[7.37,-0.379],[7.322,0.0],[0.0,0.0],[0.0,9.7],[0.3,9.7],[0.3,0.3],[7.659,0.3],[7.626,-0.107],[7.696,-0.425],[7.847,-0.726],[8.165,-1.082],[8.478,-1.302],[8.842,-1.472],[9.243,-1.586],[9.81,-1.642],[10.376,-1.586],[10.777,-1.472],[11.141,-1.302],[11.454,-1.082],[11.772,-0.726],[11.923,-0.425],[11.993,-0.107],[11.96,0.3],[19.4,0.3],[19.4,16.1],[0.3,16.1],[0.3,10.7],[0.0,10.7],[0.0,16.4],[19.7,16.4],[19.7,0.0],[12.297,0.0],[12.276,-0.253],[12.213,-0.503]],[]],[[[7.2,0.89],[7.16,0.728],[7.12,4.733],[7.039,4.814],[6.027,4.773],[5.946,4.814],[5.946,4.935],[7.079,4.935],[7.16,5.016],[7.322,5.016],[7.403,4.935],[10.032,4.976],[10.032,4.814],[7.403,4.814],[7.362,4.773],[7.322,4.49],[7.322,1.901],[7.362,1.861],[7.362,1.092]],[]],[[[12.176,4.814],[11.043,4.814],[11.043,4.935],[11.124,4.976],[12.176,4.976],[12.216,5.016],[12.216,8.333],[12.176,8.374],[10.153,8.374],[10.113,8.495],[10.153,8.535],[13.268,8.535],[13.309,8.616],[13.47,8.616],[13.43,8.414],[12.419,8.414],[12.338,8.333],[12.338,5.056],[12.419,4.976],[19.295,4.935],[19.336,4.976],[19.336,4.814],[18.648,4.854],[18.608,4.814],[12.419,4.814],[12.338,4.733],[12.338,0.93],[12.257,1.052],[12.216,4.773]],[]],[[[13.47,9.708],[13.309,9.628],[13.309,9.911],[13.632,9.951],[15.898,9.951],[16.019,9.992],[16.059,9.749]],[]],[[[15.21,11.448],[15.169,11.488],[15.21,11.61],[17.111,11.61],[17.152,11.65],[17.152,13.47],[17.273,13.47],[17.273,12.136],[17.313,12.014],[17.273,11.65],[17.313,11.61],[19.336,11.61],[19.336,11.448],[19.012,11.488],[16.059,11.488],[16.019,11.448],[16.019,10.558],[15.938,10.558],[15.938,11.367],[15.817,11.488]],[]],[[[7.322,13.47],[7.322,11.65],[7.403,11.569],[10.801,11.569],[10.841,11.61],[10.841,16.1],[11.043,16.1],[11.043,11.65],[11.124,11.569],[14.158,11.61],[14.118,11.448],[6.149,11.448],[6.027,11.407],[5.906,11.448],[5.906,11.61],[7.12,11.569],[7.16,11.61],[7.16,13.511]],[]],[[[17.313,16.1],[17.313,14.563],[17.192,14.563],[17.192,16.1]],[]]], -1.2, 1.4, 'Brick'],
  ['Main floor slab', 'Main floor', [[[[12.167,-0.019],[11.933,-0.618],[11.731,-0.977],[11.497,-1.297],[11.235,-1.573],[10.948,-1.799],[10.642,-1.973],[10.323,-2.09],[9.829,-2.157],[9.499,-2.127],[9.174,-2.039],[8.71,-1.799],[8.424,-1.573],[8.04,-1.142],[7.822,-0.802],[7.638,-0.425],[7.487,0.0],[0.0,0.0],[0.0,16.4],[19.7,16.4],[19.7,0.0]],[]]], 1.4, 1.7, 'Concrete'],
  ['Main floor walls', 'Main floor', [[[[4.106,0.373],[3.899,0.373],[3.94,1.41],[3.899,1.452],[3.899,5.101],[4.106,5.06]],[]],[[[7.133,2.53],[7.133,3.152],[7.092,3.193],[5.931,3.193],[5.931,3.276],[7.092,3.276],[7.133,3.318],[7.133,4.562],[6.719,4.645],[6.055,4.604],[6.097,4.769],[7.092,4.769],[7.133,5.101],[7.299,5.143],[7.299,4.852],[7.424,4.769],[8.709,4.769],[8.378,4.604],[8.212,4.438],[8.17,4.604],[7.382,4.604],[7.341,4.562],[7.299,3.65],[7.548,3.608],[7.258,3.028]],[]],[[[3.899,8.004],[4.064,8.004],[4.106,7.88],[4.106,6.055],[3.899,6.055],[3.899,6.428],[3.816,6.511],[0.332,6.47],[0.332,6.594],[3.857,6.636],[3.899,6.677]],[]],[[[3.857,9.954],[3.816,9.995],[0.332,9.995],[0.332,10.078],[3.857,10.12],[3.899,10.161],[3.899,11.779],[3.857,11.944],[3.899,11.986],[3.899,13.313],[4.064,13.313],[4.064,11.488],[4.147,11.405],[7.092,11.405],[7.133,11.447],[7.133,13.355],[7.299,13.355],[7.258,6.926],[7.299,6.802],[7.258,6.428],[7.299,6.18],[7.133,6.138],[7.133,11.281],[7.092,11.322],[4.147,11.322],[4.106,11.281],[4.106,9.083],[3.857,9.083]],[]],[[[4.064,14.433],[3.857,14.474],[3.857,16.009],[4.064,16.009]],[]],[[[7.299,15.677],[7.216,15.636],[7.216,15.262],[7.299,15.221],[7.299,14.433],[7.133,14.433],[7.133,16.009],[7.299,16.009]],[]],[[[11.933,-0.618],[11.731,-0.977],[11.497,-1.297],[11.235,-1.573],[10.948,-1.799],[10.642,-1.973],[10.323,-2.09],[9.995,-2.149],[9.664,-2.149],[9.336,-2.09],[8.861,-1.893],[8.564,-1.693],[8.289,-1.441],[8.04,-1.142],[7.822,-0.802],[7.638,-0.425],[7.487,0.0],[0.0,0.0],[0.0,16.4],[9.1,16.4],[9.1,16.1],[0.3,16.1],[0.3,0.3],[7.41,0.3],[7.305,1.08],[7.321,1.758],[7.434,2.42],[7.638,3.038],[7.927,3.59],[8.289,4.054],[8.71,4.412],[9.016,4.586],[9.329,4.701],[9.329,4.387],[8.976,4.229],[8.59,3.936],[8.252,3.543],[7.975,3.064],[7.769,2.517],[7.642,1.924],[7.604,1.513],[7.618,0.894],[7.718,0.29],[7.898,-0.275],[8.153,-0.779],[8.359,-1.072],[8.59,-1.324],[8.976,-1.616],[9.394,-1.796],[9.829,-1.857],[10.264,-1.796],[10.683,-1.616],[11.068,-1.324],[11.3,-1.072],[11.598,-0.619],[11.829,-0.093],[11.983,0.488],[12.04,0.894],[12.054,1.513],[11.983,2.125],[11.889,2.517],[11.683,3.064],[11.406,3.543],[11.068,3.936],[10.683,4.229],[10.329,4.387],[10.329,4.701],[10.642,4.586],[10.948,4.412],[11.369,4.054],[11.731,3.59],[12.02,3.038],[12.225,2.42],[12.338,1.758],[12.354,1.08],[12.249,0.3],[19.4,0.3],[19.4,16.1],[10.5,16.1],[10.5,16.4],[19.7,16.4],[19.7,0.0],[12.172,0.0]],[]],[[[12.193,3.608],[12.276,3.65],[12.401,3.608],[12.401,2.945],[12.193,3.442]],[]],[[[12.027,4.687],[12.027,4.769],[12.193,4.894],[12.193,7.299],[12.401,7.299],[12.401,4.894],[12.484,4.811],[19.327,4.811],[19.327,4.645],[12.442,4.645],[12.401,4.479],[12.193,4.479],[12.193,4.604]],[]],[[[19.327,10.866],[18.995,10.908],[16.589,10.866],[16.548,10.908],[14.972,10.908],[14.931,10.866],[12.442,10.866],[12.401,10.825],[12.401,8.378],[12.193,8.378],[12.193,13.064],[12.235,13.106],[12.359,13.106],[12.442,13.023],[12.401,11.115],[12.484,11.032],[19.161,10.991],[19.327,11.032]],[]],[[[12.193,14.225],[12.193,16.009],[12.442,16.009],[12.442,14.267],[12.401,14.225]],[]]], 1.7, 4.9, 'Brick'],
  ['Roof slab', 'Roof', [[[[7.377,-0.15],[-0.15,-0.15],[-0.15,16.55],[19.85,16.55],[19.85,-0.15],[12.281,-0.15],[12.068,-0.683],[11.858,-1.058],[11.613,-1.393],[11.336,-1.684],[10.871,-2.024],[10.536,-2.18],[10.186,-2.275],[9.829,-2.307],[9.472,-2.275],[9.123,-2.18],[8.787,-2.024],[8.322,-1.684],[8.046,-1.393],[7.801,-1.058],[7.591,-0.683]],[]]], 4.9, 5.2, 'Concrete'],
  # Windows: thin glass panes placed 4 cm outside the wall face.
  # Main floor windows 1.2 m wide, sill at +2.60 m (0.9 m above the floor), 1.7 m high; three on the oval bay.
  ['Window main 1', 'Windows and doors', [[[[1.83,16.41],[1.83,16.47],[0.63,16.47],[0.63,16.41]],[]]], 2.6, 4.3, 'Glass'],
  ['Window main 2', 'Windows and doors', [[[[4.29,16.41],[4.29,16.47],[3.09,16.47],[3.09,16.41]],[]]], 2.6, 4.3, 'Glass'],
  ['Window main 3', 'Windows and doors', [[[[6.75,16.41],[6.75,16.47],[5.55,16.47],[5.55,16.41]],[]]], 2.6, 4.3, 'Glass'],
  ['Window main 4', 'Windows and doors', [[[[14.13,16.41],[14.13,16.47],[12.93,16.47],[12.93,16.41]],[]]], 2.6, 4.3, 'Glass'],
  ['Window main 5', 'Windows and doors', [[[[16.59,16.41],[16.59,16.47],[15.39,16.47],[15.39,16.41]],[]]], 2.6, 4.3, 'Glass'],
  ['Window main 6', 'Windows and doors', [[[[19.05,16.41],[19.05,16.47],[17.85,16.47],[17.85,16.41]],[]]], 2.6, 4.3, 'Glass'],
  ['Window main 7', 'Windows and doors', [[[[1.83,-0.07],[1.83,-0.01],[0.63,-0.01],[0.63,-0.07]],[]]], 2.6, 4.3, 'Glass'],
  ['Window main 8', 'Windows and doors', [[[[4.29,-0.07],[4.29,-0.01],[3.09,-0.01],[3.09,-0.07]],[]]], 2.6, 4.3, 'Glass'],
  ['Window main 9', 'Windows and doors', [[[[16.59,-0.07],[16.59,-0.01],[15.39,-0.01],[15.39,-0.07]],[]]], 2.6, 4.3, 'Glass'],
  ['Window main 10', 'Windows and doors', [[[[19.05,-0.07],[19.05,-0.01],[17.85,-0.01],[17.85,-0.07]],[]]], 2.6, 4.3, 'Glass'],
  ['Window main 11', 'Windows and doors', [[[[-0.01,1.965],[-0.07,1.965],[-0.07,0.765],[-0.01,0.765]],[]]], 2.6, 4.3, 'Glass'],
  ['Window main 12', 'Windows and doors', [[[[-0.01,4.695],[-0.07,4.695],[-0.07,3.495],[-0.01,3.495]],[]]], 2.6, 4.3, 'Glass'],
  ['Window main 13', 'Windows and doors', [[[[-0.01,7.425],[-0.07,7.425],[-0.07,6.225],[-0.01,6.225]],[]]], 2.6, 4.3, 'Glass'],
  ['Window main 14', 'Windows and doors', [[[[-0.01,10.155],[-0.07,10.155],[-0.07,8.955],[-0.01,8.955]],[]]], 2.6, 4.3, 'Glass'],
  ['Window main 15', 'Windows and doors', [[[[-0.01,12.885],[-0.07,12.885],[-0.07,11.685],[-0.01,11.685]],[]]], 2.6, 4.3, 'Glass'],
  ['Window main 16', 'Windows and doors', [[[[-0.01,15.615],[-0.07,15.615],[-0.07,14.415],[-0.01,14.415]],[]]], 2.6, 4.3, 'Glass'],
  ['Window main 17', 'Windows and doors', [[[[19.77,1.965],[19.71,1.965],[19.71,0.765],[19.77,0.765]],[]]], 2.6, 4.3, 'Glass'],
  ['Window main 18', 'Windows and doors', [[[[19.77,4.695],[19.71,4.695],[19.71,3.495],[19.77,3.495]],[]]], 2.6, 4.3, 'Glass'],
  ['Window main 19', 'Windows and doors', [[[[19.77,7.425],[19.71,7.425],[19.71,6.225],[19.77,6.225]],[]]], 2.6, 4.3, 'Glass'],
  ['Window main 20', 'Windows and doors', [[[[19.77,10.155],[19.71,10.155],[19.71,8.955],[19.77,8.955]],[]]], 2.6, 4.3, 'Glass'],
  ['Window main 21', 'Windows and doors', [[[[19.77,12.885],[19.71,12.885],[19.71,11.685],[19.77,11.685]],[]]], 2.6, 4.3, 'Glass'],
  ['Window main 22', 'Windows and doors', [[[[19.77,15.615],[19.71,15.615],[19.71,14.415],[19.77,14.415]],[]]], 2.6, 4.3, 'Glass'],
  ['Window main 23', 'Windows and doors', [[[[11.135,-1.73],[11.18,-1.77],[11.837,-1.015],[11.791,-0.976]],[]]], 2.6, 4.3, 'Glass'],
  ['Window main 24', 'Windows and doors', [[[[9.329,-2.167],[9.329,-2.227],[10.329,-2.227],[10.329,-2.167]],[]]], 2.6, 4.3, 'Glass'],
  ['Window main 25', 'Windows and doors', [[[[7.867,-0.976],[7.822,-1.015],[8.479,-1.77],[8.524,-1.73]],[]]], 2.6, 4.3, 'Glass'],
  # Souterrain windows: small (1.0 x 0.8 m), just above ground level for daylight in the basement.
  ['Window souterrain 1', 'Windows and doors', [[[[1.73,16.41],[1.73,16.47],[0.73,16.47],[0.73,16.41]],[]]], 0.25, 1.05, 'Glass'],
  ['Window souterrain 2', 'Windows and doors', [[[[4.19,16.41],[4.19,16.47],[3.19,16.47],[3.19,16.41]],[]]], 0.25, 1.05, 'Glass'],
  ['Window souterrain 3', 'Windows and doors', [[[[6.65,16.41],[6.65,16.47],[5.65,16.47],[5.65,16.41]],[]]], 0.25, 1.05, 'Glass'],
  ['Window souterrain 4', 'Windows and doors', [[[[9.11,16.41],[9.11,16.47],[8.11,16.47],[8.11,16.41]],[]]], 0.25, 1.05, 'Glass'],
  ['Window souterrain 5', 'Windows and doors', [[[[11.57,16.41],[11.57,16.47],[10.57,16.47],[10.57,16.41]],[]]], 0.25, 1.05, 'Glass'],
  ['Window souterrain 6', 'Windows and doors', [[[[14.03,16.41],[14.03,16.47],[13.03,16.47],[13.03,16.41]],[]]], 0.25, 1.05, 'Glass'],
  ['Window souterrain 7', 'Windows and doors', [[[[16.49,16.41],[16.49,16.47],[15.49,16.47],[15.49,16.41]],[]]], 0.25, 1.05, 'Glass'],
  ['Window souterrain 8', 'Windows and doors', [[[[18.95,16.41],[18.95,16.47],[17.95,16.47],[17.95,16.41]],[]]], 0.25, 1.05, 'Glass'],
  ['Window souterrain 9', 'Windows and doors', [[[[1.73,-0.07],[1.73,-0.01],[0.73,-0.01],[0.73,-0.07]],[]]], 0.25, 1.05, 'Glass'],
  ['Window souterrain 10', 'Windows and doors', [[[[4.19,-0.07],[4.19,-0.01],[3.19,-0.01],[3.19,-0.07]],[]]], 0.25, 1.05, 'Glass'],
  ['Window souterrain 11', 'Windows and doors', [[[[16.49,-0.07],[16.49,-0.01],[15.49,-0.01],[15.49,-0.07]],[]]], 0.25, 1.05, 'Glass'],
  ['Window souterrain 12', 'Windows and doors', [[[[18.95,-0.07],[18.95,-0.01],[17.95,-0.01],[17.95,-0.07]],[]]], 0.25, 1.05, 'Glass'],
  ['Window souterrain 13', 'Windows and doors', [[[[19.77,1.865],[19.71,1.865],[19.71,0.865],[19.77,0.865]],[]]], 0.25, 1.05, 'Glass'],
  ['Window souterrain 14', 'Windows and doors', [[[[19.77,4.595],[19.71,4.595],[19.71,3.595],[19.77,3.595]],[]]], 0.25, 1.05, 'Glass'],
  ['Window souterrain 15', 'Windows and doors', [[[[19.77,7.325],[19.71,7.325],[19.71,6.325],[19.77,6.325]],[]]], 0.25, 1.05, 'Glass'],
  ['Window souterrain 16', 'Windows and doors', [[[[19.77,10.055],[19.71,10.055],[19.71,9.055],[19.77,9.055]],[]]], 0.25, 1.05, 'Glass'],
  ['Window souterrain 17', 'Windows and doors', [[[[19.77,12.785],[19.71,12.785],[19.71,11.785],[19.77,11.785]],[]]], 0.25, 1.05, 'Glass'],
  ['Window souterrain 18', 'Windows and doors', [[[[19.77,15.515],[19.71,15.515],[19.71,14.515],[19.77,14.515]],[]]], 0.25, 1.05, 'Glass'],
  # Entrance on the north side (with steps up to the main floor) and a side door to the souterrain.
  ['Front door', 'Windows and doors', [[[[10.5,16.2],[10.5,16.42],[9.1,16.42],[9.1,16.2]],[]]], 1.7, 4.0, 'Door'],
  ['Front steps', 'Windows and doors', [[[[11.0,16.4],[11.0,18.2],[8.6,18.2],[8.6,16.4]],[]]], 0, 1.7, 'Concrete'],
  ['Souterrain door', 'Windows and doors', [[[[0.2,9.7],[0.2,10.7],[-0.02,10.7],[-0.02,9.7]],[]]], -1.2, 0.9000000000000001, 'Door'],
]

# --- Build: footprint -> face -> Push/Pull -----------------------------------
DATA.each do |name, tag, polys, z0, z1, matname|
  # Put every element in its floor's tag, inside one parent group per tag.
  layer = model.layers[tag] || model.layers.add(tag)
  parent = groups[tag] ||= begin g = ents.add_group; g.name = tag; g.layer = layer; g end
  # Each element gets its own sub-group so its geometry does not merge with neighbours.
  g = parent.entities.add_group; g.name = name; g.layer = layer; g.material = mats[matname]
  polys.each do |outer, holes|
    begin
      # 1) draw the outline as a horizontal face at the bottom height
      f = g.entities.add_face(outer.map { |x,y| pt.call(x,y,z0) })
      next unless f
      # 2) cut the holes: draw the inner outline, then erase that inner face
      holes.each do |h|
        hf = g.entities.add_face(h.map { |x,y| pt.call(x,y,z0) }) rescue nil
        hf.erase! if hf && hf.valid?
      end
      # 3) make sure the face points up, then Push/Pull it to the top height
      f.reverse! if f.normal.z < 0
      f.pushpull((z1 - z0).m)
    rescue => e
      failed += 1   # skip a bad outline instead of stopping the whole model
    end
  end
end

# --- Hipped roof ---------------------------------------------------------------
# A hipped roof cannot be made by a vertical Push/Pull, so I draw its four sloped
# faces directly: two trapezoids (south and north) and two triangles (east and west).
# Eaves overhang 0.4 m at +5.20 m; the ridge runs east-west at about +11.2 m.
roof_layer = model.layers['Roof'] || model.layers.add('Roof')
rg = (groups['Roof'] ||= ents.add_group).entities.add_group
rg.name = 'Hipped roof'; rg.layer = roof_layer; rg.material = mats['Roof tiles']
[[[-0.4,-0.4,5.2],[20.1,-0.4,5.2],[11.5,8.2,11.222],[8.2,8.2,11.222]],[[20.1,-0.4,5.2],[20.1,16.8,5.2],[11.5,8.2,11.222]],[[20.1,16.8,5.2],[-0.4,16.8,5.2],[8.2,8.2,11.222],[11.5,8.2,11.222]],[[-0.4,16.8,5.2],[-0.4,-0.4,5.2],[8.2,8.2,11.222]]].each { |face| rg.entities.add_face(face.map { |x,y,z| pt.call(x,y,z) }) }

# --- Close the undo step for the model ---------------------------------------
model.commit_operation
puts "B1 villa built (#{failed} pieces skipped)."

# =============================================================================
#  PART 2 - SCENES (one scene = one view on the LayOut sheet)
# =============================================================================
# A scene remembers the camera AND which tags are hidden. For each view I set
# the tags, set the camera, then save it as a scene.
# Parallel projection (perspective = false) is needed for drawings to scale.
def add_scene(model, name, eye, target, up, perspective, hidden_tags)
  old = model.pages[name]
  model.pages.erase(old) if old                       # replace if it already exists
  model.layers.each { |tag| tag.visible = !hidden_tags.include?(tag.name) }
  cam = Sketchup::Camera.new(eye, target, up, perspective)
  model.active_view.camera = cam
  model.active_view.zoom_extents
  page = model.pages.add(name)
  page.use_hidden_layers = true                       # store the hidden tags
  page.use_camera = true
  page
end

centre = pt.call(9.85, 7.0, 0)                        # middle of the villa (with the bay)
up_y   = Geom::Vector3d.new(0, 1, 0)                  # north at the top of the plans
up_z   = Geom::Vector3d.new(0, 0, 1)

# Scene 1 - souterrain plan: look straight down, hide everything above it.
add_scene(model, 'Plan - Souterrain', pt.call(9.85, 7.0, 60), centre, up_y, false,
          ['Main floor', 'Roof'])
# Scene 2 - main floor plan: hide the roof so the walls and rooms are visible.
add_scene(model, 'Plan - Main floor', pt.call(9.85, 7.0, 60), centre, up_y, false,
          ['Roof'])
# Scene 3 - south elevation (bay side): look north, no perspective.
add_scene(model, 'South elevation', pt.call(9.85, -60, 4), pt.call(9.85, 0, 4), up_z, false, [])
# Scene 4 - 3D view from the south-east, with perspective.
add_scene(model, '3D view', pt.call(42, -32, 26), pt.call(9.85, 8.2, 3), up_z, true, [])

model.layers.each { |tag| tag.visible = true }        # show everything again
model.pages.selected_page = model.pages['3D view']

# =============================================================================
#  PART 3 - SAVE THE SKETCHUP MODEL
# =============================================================================
# LayOut links to a saved .skp file, so the model is saved first,
# next to this script.
folder   = File.dirname(__FILE__)
skp_path = File.join(folder, 'B1_villa.skp')
model.save(skp_path)
puts "Saved #{skp_path}"

# =============================================================================
#  PART 4 - LAYOUT SHEET (A3 landscape) + PDF
# =============================================================================
# The LayOut Ruby API measures the paper in INCHES, with (0, 0) at the
# top-left corner of the page and y going DOWN.
MM = 1 / 25.4                                         # 1 mm in inches

begin
  doc = Layout::Document.new
  doc.page_info.width  = 420 * MM                     # A3 landscape
  doc.page_info.height = 297 * MM
  page  = doc.pages[0]
  layer = doc.layers[0]

  # Helper: a viewport showing one scene of B1_villa.skp.
  # Scene numbers in LayOut: 0 = "Last saved view", then my scenes 1-4.
  def add_view(doc, layer, page, skp_path, scene, x, y, w, h, scale)
    vp = Layout::SketchUpModel.new(skp_path, Geom::Bounds2d.new(x * MM, y * MM, w * MM, h * MM))
    vp.current_scene = scene
    vp.render_mode = Layout::SketchUpModel::HYBRID_RENDER   # sharp lines + colours
    if scale                                                 # drawings to scale
      vp.preserve_scale_on_resize = true
      vp.scale = scale
    end
    doc.add_entity(vp, layer, page)
    vp.render
    vp
  end

  # Helper: a text label at x, y (mm from the top-left), with a font size.
  def add_text(doc, layer, page, text, x, y, size)
    t = Layout::FormattedText.new(text, Geom::Point2d.new(x * MM, y * MM),
                                  Layout::FormattedText::ANCHOR_TYPE_TOP_LEFT)
    style = t.style
    style.font_size = size
    t.style = style
    doc.add_entity(t, layer, page)
  end

  # Helper: a rectangle (frame / title block box).
  def add_box(doc, layer, page, x, y, w, h)
    doc.add_entity(Layout::Rectangle.new(Geom::Bounds2d.new(x * MM, y * MM, w * MM, h * MM)), layer, page)
  end

  # Page frame
  add_box(doc, layer, page, 10, 10, 400, 277)

  # Top row: the two floor plans at 1:125 (19.7 m x 8 mm/m = 158 mm wide)
  add_text(doc, layer, page, 'Souterrain (basement) - floor -1.20 m - scale 1:125', 16, 14, 11)
  add_view(doc, layer, page, skp_path, 1, 14, 22, 190, 165, 1.0 / 125)
  add_text(doc, layer, page, 'Hoofdverdieping (main floor) - floor +1.70 m - scale 1:125', 214, 14, 11)
  add_view(doc, layer, page, skp_path, 2, 212, 22, 190, 165, 1.0 / 125)

  # Bottom row: south elevation 1:200, 3D view (no scale), title block
  add_text(doc, layer, page, 'South elevation (bay side) - scale 1:200', 16, 192, 11)
  add_view(doc, layer, page, skp_path, 3, 14, 200, 140, 82, 1.0 / 200)
  add_text(doc, layer, page, '3D view (south-east)', 162, 192, 11)
  add_view(doc, layer, page, skp_path, 4, 160, 200, 150, 82, nil)

  # Title block
  add_box(doc, layer, page, 318, 196, 88, 86)
  add_text(doc, layer, page, 'EXERCISE B1 - 3D CADASTRE', 322, 200, 12)
  add_text(doc, layer, page, "Villa: souterrain + main floor\n\n" \
                             "Course: 3D Digital Twins\nITC, University of Twente\n\n" \
                             "Drawn by: Jessica Middleton\n" \
                             "Date: #{Time.now.strftime('%d %b %Y')}\n\n" \
                             "Plans 1:125, elevation 1:200 (A3)\n" \
                             "Heights assumed (not on the plans)", 322, 210, 9)

  # Save the LayOut file and export the PDF next to the .skp
  layout_path = File.join(folder, 'B1_villa.layout')
  pdf_path    = File.join(folder, 'B1_villa.pdf')
  doc.save(layout_path)
  doc.export(pdf_path)
  puts "Saved #{layout_path}"
  puts "Exported #{pdf_path}"
rescue => e
  # If the LayOut part fails, the model and scenes are still saved -
  # then use File > Send to LayOut and place the 4 scenes by hand.
  puts "LayOut step failed: #{e.message}"
end

Sketchup.active_model.active_view.zoom_extents
puts 'Done.'
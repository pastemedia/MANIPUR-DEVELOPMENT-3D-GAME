# Manipur • Chief Minister — 3.5

A free, offline 3D strategy prototype made with Godot 4.7.2 and Blender 4.3.2. The player governs a simulated Manipur in five-year terms. Original code is MIT and original art is CC BY 4.0. Photographs and photo-mapped adaptations retain their individual licences. See NOTICE.txt for image, geographic data, font and engine credits.

The repository retains its original GPLv3 text in [LICENSE](LICENSE). The v3.5 game code and generator scripts retain their [MIT licence](LICENSE-MIT). See [NOTICE.txt](NOTICE.txt) for asset-specific terms.

![Museum express in version 3.5](docs/Kangla-3.5.png)

[Android downloads](https://github.com/pastemedia/MANIPUR-DEVELOPMENT-3D-GAME/releases) · [Test results](tests/results.txt) · [Visual review](REVIEW.md)

## New in 3.5

Open **Auto route** on the map. Choose **Museum express** before driving, or after finishing a run. The simulated course follows market blocks to a forecourt inspired by Kangla Museum. The photographs at **Photos** show the museum and Paona Bazaar, both by PP Yoonus. Fifteen source images are available offline. Streets, stops and traffic are game layouts. The course is not a navigation guide.

| Challenge | Riders | Time | Stop tolerance | Monthly grant |
|---|---:|---:|---:|---:|
| Local | 3 | 30 seconds | ±2.45 m | ₹25–40 Cr |
| Museum express | 4 | 27 seconds | ±1.70 m | ₹35–55 Cr |

Tap **Go** to accelerate. Tap **Brake** when the marker reaches the green section. After boarding, start again. Every stop within 0.8 m of centre earns ₹5 Cr on completion. Fund Kangla Palace’s interpretation centre before completing Museum express for an additional ₹10 Cr. Each route pays once per in-game month. Replay for practice. Existing saves retain their local route award.

**Camera** cycles between three views. Riders wave, turn, approach and duck into the vehicle. Walkers have moving knees, elbows, clothes and bags. The taxi and cars have rotating wheel details. The upgraded road has crossings, rain highlights and an illuminated headlight area. Shops have rooftop tanks, drains, trim and photo-textured upper storeys.

On Android, distant walkers and buildings use simplified geometry. Road markings share a single mesh, and the satellite textures use a smaller import format. Battery saver shortens the distance for detailed geometry, reduces traffic and turns off directional shadows. Test captures of the route are available with `godot -- photo heritage`. This screenshot mode stages representative game states without writing the campaign save.
## New in 3.4

Open **Ima Keithel** from the map. Tap **Change goods** to cycle a counter between handloom, produce and fish. The **+** button moves the camera closer. **Real photos** opens the two new Imphal photographs and preserves your draft. All fifteen gallery images work offline.

Opening the simulated market costs ₹54 crore once. One confirmed layout per game month is allowed. Later changes are free. The totals apply to Imphal West while the plan operates. The market earns money when the game month advances. Previewing goods never spends funds.

| Counter | Jobs | Base net per month | Local trust |
|---|---:|---:|---:|
| Handloom | 85 | ₹2 Cr | 0 |
| Produce | 45 | ₹0 Cr | +2 |
| Fish | 115 | ₹1 Cr | 0 |

Every quarter, demand changes. Each matching counter adds ₹2 Cr per month. Exactly two matches add a further ₹3 Cr per month. Carrying all three categories adds four local trust points. Selling fish with road access in Imphal West adds ₹2 Cr per month across the market. Flooding interrupts that bonus. The market does not replace the trade construction prerequisite for the heritage circuit.

The hall is an artistic reconstruction. Two photographs by PP Yoonus supply interior views, textile surfaces and product details. Vendors in the background are part of the photographs. The furniture, produce, lights, columns and fish are procedural geometry. The Paona Bazaar driving route now includes photo-textured textiles as well. See [the credits](NOTICE.txt) for the original images and adaptation terms.

Run `python3 tools/market.py` to regenerate the hall and stock meshes. Run `godot -- photo hall` in a graphical session to capture the wide view, a counter close-up and an approved layout.

## New in 3.3

Choose **Auto route** on the state map. This 30-second driving challenge uses a simulated Paona Bazaar street in Imphal. Tap **Go** once to accelerate. The gold marker predicts where the taxi will stop if you brake now. Tap **Brake** as the marker reaches green, wait for boarding, then tap **Go** again. Stop within 2.45 m of each bay centre. A stop within 0.8 m earns a precision bonus. Rain lengthens braking distance. Switch the rear camera with **Camera**, or open **Photos** to inspect the three references. The route pauses the budget clock.

Three pickups earn ₹25 Cr plus ₹5 Cr for each precise stop. The first successful run pays each in-game month. Missed stops and timeouts allow immediate retries. Later runs in the same month are for practice. The grant month persists in the campaign save. Returning to the map ends an unfinished run.

The street uses projected façade details from PP Yoonus’s 2013 bazaar photograph, with modeled storefronts, shutters, open stalls, wires and balconies. Two Imphal shopping photographs by Herojit th informed the taxi colours, canopy and pedestrian clothing. The vehicles and people are original stylized meshes. This route repeats 36 m of scenery. It is a fictional driving course and does not reconstruct the surveyed street or identify its residents. The six landmark views also use updated pedestrians, taxis and shop detail. Sources and licence terms are in NOTICE.txt.

Run `python3 tools/paona.py` to regenerate the avenue, traffic, pedestrians, market and hills. The script imports street.py. Use `godot -- photo auto` in a graphical session for three route snapshots. The included APK is debug-signed. Enable Battery saver under the weather clock to lower scene resolution, crowd and traffic density and disable directional shadows.

## New in 3.2

Tap **Loktak pier** or the lake label on the map. Choose a project to preview it, then tap **Fund** to spend once. The budget clock pauses during planning. Open projects stay visible and contribute to Bishnupur every month. **Real photo** opens the gallery and returns to the pier. Existing saves start with no lake investments.

| Project | Cost (₹ Cr) | Jobs | Monthly net (₹ Cr) | Local trust | Ecology |
| --- | ---: | ---: | ---: | ---: | ---: |
| Reed nursery | 38 | 90 | −1 | +4 | +14 |
| Boat cooperative | 65 | 260 | +3 | +3 | −8 |
| Lakeside lodge | 88 | 340 | +5 | +2 | −13 |

The lodge needs boat access. Expansion that reduces district ecology below 60 is blocked. If the lodge is blocked, restore habitat with the nursery or build a wetland reserve in Bishnupur. Lake projects count toward district jobs, revenue and trust. They are separate from the specific construction objectives and quarterly requests.

The scene is an imagined daylight development on a licensed photograph of Loktak Lake. The pier and buildings are original procedural meshes, with simulated reflections and a photographic timber texture. The scene uses a fixed camera. The displayed values are game rules. For screenshot checks run `godot -- photo pier` in a graphical session.

## New in 3.1

Street view and the nearest site on the close map now use 3D landmarks fitted to photographs. Tap **Real photo** in Street view to compare the model with its source. **Photo gallery** on the map and Real photo at Loktak pier open fifteen offline photographs. The six structures use street-facing source imagery, with modeled depth and simplified sides. At wider zoom levels the map keeps its symbolic models. Vehicles, pedestrians and surrounding structures remain stylized. The map uses satellite imagery for the lake. Two lake photos are included in the gallery.

The generator scripts use NumPy. From the project directory, run `python3 tools/paona.py` for traffic and street objects and `python3 tools/facades.py` for the six landmark meshes. All inputs for running the game are bundled. Photo coordinates are normalized to reference dimensions at mesh generation. Run `godot --headless --import` before testing. The command `godot -- photo photos` on a graphical Linux session runs the screenshot pass. The source pack contains original image files. Godot imports scaled versions with mipmaps to reduce memory use.

The files art/photos/0.jpg through 5.jpg correspond to art/street/site0.meshbin through site5.meshbin. Each paired photo and its mapped adaptation follow the same CC BY-SA licence in NOTICE.txt. Images 6 and 7 show Loktak Lake. Poly Haven's asphalt and brick textures are CC0.

## Features from 3.0

- **Street view** opens a perspective scene. Drag horizontally to orbit or vertically to raise the camera. Pinch or use + and − to zoom. Previous and Next cover all six sites. Site project returns to the corresponding map investment. These streets share an original model of a commercial avenue, and each site has a distinct landmark. The scenes illustrate the area rather than reproducing surveyed architecture.
- **Traffic survey** gives you 25 seconds to tap five different vehicles with gold markers. The game pauses the monthly budget clock while the survey is active. You can retry if time runs out. Collect ₹15 crore once per month.
- **District requests** offers two priorities every quarter. Complete the two required buildings for either and return to claim one grant. A run of consecutive quarters raises grants from ₹50 crore to ₹80 crore in ₹10 crore steps. Every third grant adds one point of public trust, subject to the mandate cap. Previous projects qualify. Skipping a quarter resets the run.
- **Sky and performance** opens when you tap the weather clock. The automatic 144-second day at 1× runs independently of the budget month. Seasonal rain, cloud, mist and clear skies rotate while playing. Heavy weather slows road traffic in street scenes. Choose a time or weather for a fixed preview, then use Auto to resume. Weather previews do not alter the flood simulation.
- **Battery saver** reduces rendering resolution and crowd density, switches off directional shadows, and caps Android at 30 FPS. The setting persists across launches. Default Android mode targets up to 60 FPS. These are caps, with no physical phone benchmark yet.

## Play

Install the debug APK on an Android arm64 or x86_64 device with OpenGL ES 3 support. It has a development signature. This build is for testing. For desktop, open project.godot in Godot 4.7.2, wait for imports, and press F5.

1. Start with ₹1,000 crore. Tap each Connect Manipur objective to review the project in the intended district. Construct a road and health centre in Bishnupur, a school in Imphal West and a wetland reserve in Bishnupur to earn ₹120 crore.
2. Drag the map, pinch to zoom and twist to rotate. Mouse controls use left drag, wheel and right drag. The compass resets north. Select a pin or open Districts for all 16 districts. The map hides overlapping labels.
3. Build allocates one project to a predetermined site in the selected district. Check capital and recurring costs. A local priority earns 20% extra base jobs. A road or bridge boosts local jobs by 25% while services are connected. Nature projects add tourism jobs. Housing reduces exposure to land price increases.
4. Cabinet changes budget policy. Reports shows the net monthly balance and allows an instant one-month advance. Time runs at 180 seconds per month at 1× and pauses during decisions. Space pauses on desktop. The menu includes help, save, restart and sandbox.
5. July brings flood risk to a rotating district. Local flood shelters or drains prevent it. December decisions include land sales, festivals and rural services. Selling public land increases housing pressure. Use tourism projects to offset festival costs.
6. At month 60 and every 60 months thereafter, reach 50% statewide trust and at least eight districts with projects. The jobs goal is optional. A victory adds ₹250 crore. After defeat you can continue in sandbox or restart.

7. Tap Heritage circuit to visit six mapped sites. Each site requires a supporting sector in its district. Build through the shortcut, then return to the site and fund its improvement. A site adds 120 simulated jobs, three local trust points and a monthly ₹1 crore, doubled by working road access. Finish all six for a one-time ₹150 crore grant.

The game saves after decisions, each month and on app suspension in user://manipur-v1.json. A new campaign or sandbox replaces that slot after confirmation. Camera position and partial months are transient.

## Build and test

Run these from the project directory with the matching Godot version.

```sh
godot --headless --import
godot --headless -s tests/check.gd
godot --headless -s tests/input.gd
godot --headless -s tests/v3.gd
godot --headless -s tests/lake.gd
godot --headless -s tests/route.gd
godot --headless -s tests/market.gd
mkdir -p ../builds
godot --headless --export-debug Android ../builds/Manipur-CM-3.5.apk
```

The Android export requires a matching Godot debug template, JDK, Android platform tools, build tools and a local debug keystore configured in Editor Settings. The export uses the built-in template without Gradle. No keys are included. A graphical session can run `godot -- photo full` on Linux for a scripted screenshot pass in /tmp. It skips loading and saving the campaign.

## Data and artwork

The game ships with generated assets. To regenerate street assets, run `python3 tools/paona.py` with NumPy installed. Together with tools/market.py and tools/facades.py the generators write 31 binary meshes containing positions, normals, colours and material or animation identifiers. The shader animates arms and legs and switches windows and lamps with daylight. For a desktop render check use `godot -- photo v3` in a graphical Linux session. Test snapshots are written under /tmp. The six-scene isolated renderer is `godot -s tests/street.gd`. To regenerate the models use `blender -b -P tools/models.py`. Blender writes reusable glTF meshes to art. Game code batches the repeated models. Terrain uses a 361 × 361 grid at approximately 750 m per sample, a local equirectangular projection around 93.90° E, 24.70° N, exaggerated elevations and reduced detail at state scale.

To reproduce the relief image on Linux, install GDAL, NumPy, SciPy, Pillow and curl. Run the following in a fresh temporary workspace with the project as current directory.

```sh
mkdir -p /tmp/dem
for x in {386..392}; do
  for y in {217..222}; do
    curl -fLsS --retry 3 "https://s3.amazonaws.com/elevation-tiles-prod/terrarium/9/$x/$y.png" -o "/tmp/dem/$x-$y.png"
  done
done
for ext in shp shx dbf prj; do
  curl -fLsS "https://raw.githubusercontent.com/datameet/maps/master/States/Admin2.$ext" -o "/tmp/state.$ext"
done
ogr2ogr -f GeoJSON /tmp/m.json /tmp/state.shp -where "ST_NM='Manipur'" -simplify 0.002
python3 tools/terrain.py
godot --headless --import
```

## Version 2 geographic data

The game includes OpenStreetMap geometry under ODbL. The source extract was Geofabrik's North-Eastern Zone. The simplified and clipped segment and footprint data is included in tools/osm.ndjson as one [type, OSM ID, coordinates] array per line. In these kilometre coordinates, longitude = 93.9 + x/101 and latitude = 24.7 - z/111. Generated layers can be reused subject to the terms in NOTICE.txt. Later source snapshots may differ.

The road layer contains 588 arterial, 724 connector and 13,889 local sections. Local streets concentrate on 93.66–94.07° E and 24.42–24.92° N. There are 725 river sections and 3,603 mapped footprints. Buildings use simplified roofs and façades. Only 47 footprints supplied level counts. The rest have estimated heights. Landmark models are interpretive and enlarge for readability. Road widths are exaggerated. New game projects are fictional. The simulation uses district-level effects, preset sites and a sample of traffic routes. No surveyed district boundaries, parcel simulation or live traffic are included.

The satellite texture uses modified Copernicus Sentinel-2 imagery acquired on 26 February 2025. The central valley has approximately 20 m sampling and the eastern extension approximately 40 m. The outer state uses elevation shading. Water uses the OSM lake mask and imagery. Shorelines vary seasonally. The state is depicted with exaggerated relief. All public finances and population figures are simulated.

### Rebuild optional map assets

After the elevation steps above, install Shapely 2.1+ and run from the project directory. The supplied assets allow offline play without these downloads.

```sh
curl -fLsS https://download.geofabrik.de/asia/india/north-eastern-zone/north-eastern-zone-latest.osm.pbf -o /tmp/ne.osm.pbf
ogr2ogr -f GPKG /tmp/map.gpkg /tmp/ne.osm.pbf -spat 92.95 23.77 94.8 25.75 points lines multipolygons
python3 tools/map.py
python3 tools/pack.py
mv art/osm.bin /tmp/osm.bin
python3 tools/relief2.py
root=https://sentinel-cogs.s3.us-west-2.amazonaws.com/sentinel-s2-l2a-cogs/46/R
curl -fLsS "$root/EN/2025/2/S2C_46REN_20250226_0_L2A/TCI.tif" -o /tmp/imphal.tif
curl -fLsS "$root/FN/2025/2/S2C_46RFN_20250226_0_L2A/TCI.tif" -o /tmp/east.tif
gdalwarp -overwrite -t_srs EPSG:4326 -te 93.962 24.38 94.95 25.018 -ovr 1 -ts 2464 1760 -r bilinear /tmp/east.tif /tmp/eastcrop.tif
python3 tools/imagery.py
python3 tools/eastern.py
godot --headless --import
```

The project is unaffiliated with government agencies. An Android device was unavailable for performance testing.

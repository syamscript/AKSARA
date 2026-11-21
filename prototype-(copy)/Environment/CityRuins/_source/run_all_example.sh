#!/bin/bash
# Full pipeline: generate art -> copy into Godot project -> import -> build TileSet + scenes
set -e
TOOLS=/home/claude/tools
OUT=/home/claude/out
PROJ="/home/claude/aksara/prototype-(copy)"
ENV="$PROJ/Environment/CityRuins"
cd "$TOOLS"
python3 gen_terrain.py $OUT >/dev/null
python3 gen_building.py $OUT >/dev/null
python3 gen_props.py $OUT >/dev/null
python3 gen_bg.py $OUT >/dev/null
python3 level.py $OUT $OUT
mkdir -p "$ENV"/{Tilesets,Props,Backgrounds,Lights,Data,Scenes,Scripts,Tools,Preview,_source}
cp $OUT/terrain_city.png $OUT/building_city.png "$ENV/Tilesets/"
cp $OUT/props_urban.png $OUT/nature.png "$ENV/Props/"
cp $OUT/bg_*.png $OUT/fg_4_foreground.png $OUT/dust_particle.png "$ENV/Backgrounds/"
cp $OUT/light_cyan.png "$ENV/Lights/"
cp $OUT/terrain_city.json $OUT/building_city.json $OUT/props_urban.json $OUT/nature.json $OUT/level.json "$ENV/Data/"
cp $TOOLS/godot/Scripts/*.gd "$ENV/Scripts/"
cp $TOOLS/godot/build_city_ruins.gd "$ENV/Tools/"
cp $TOOLS/px.py $TOOLS/gen_*.py $TOOLS/level.py "$ENV/_source/"
touch "$ENV/_source/.gdignore" "$ENV/Data/.gdignore" 2>/dev/null || true
rm -f "$ENV/Data/.gdignore"   # Data must stay visible to FileAccess in exported builds? (only needed by the editor tool)
cd "$PROJ"
godot --headless --path . --import >/tmp/import.log 2>&1 || true
godot --headless --path . --script res://Environment/CityRuins/Tools/build_city_ruins.gd 2>&1 | grep -v "^$" | tail -20

# Get the directory where this script is located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Use local scripts from scripts directory
SCRIPTS_DIR="$SCRIPT_DIR/scripts"
export PATH=$PATH:$SCRIPTS_DIR

cd "$SCRIPT_DIR/graphics"

custom_dither.py

cd detailed
cd 64
if [ ! -d pygen ]; then
  mkdir pygen
fi
cp -p *2x2*_32bpp.png pygen/
rm pygen/house2x2_warehouse_32bpp.png
rm pygen/house2x2_superstore_32bpp.png
rm pygen/house2x2_skyscraper_32bpp.png
building_shapeproc.py 1 temperate
building_baseshapeproc.py 1 temperate
building_shapeproc.py 1 temperate True
building_baseshapeproc.py 1 temperate True
custom_dither.py
mask_tiles.py pygen/house2x2_warehouse house2x2_warehouse_tilemask.png 1
mask_tiles.py pygen/house2x2_warehouse_snow house2x2_warehouse_tilemask.png 1
mask_tiles.py pygen/ground2x2_warehouse_base ground2x2_warehouse_tilemask.png 1
mask_tiles.py pygen/house2x2_superstore house2x2_superstore_tilemask.png 1
mask_tiles.py pygen/house2x2_superstore_snow house2x2_superstore_tilemask.png 1
mask_tiles.py pygen/ground2x2_superstore_base ground2x2_superstore_tilemask.png 1
mask_tiles.py pygen/house2x2_skyscraper house2x2_skyscraper_tilemask.png 1
mask_tiles.py pygen/house2x2_skyscraper_snow house2x2_skyscraper_tilemask.png 1
mask_tiles.py pygen/ground2x2_skyscraper_base ground2x2_skyscraper_tilemask.png 1
cd pygen
custom_dither.py
cd ../../..

cd detailed
cd 256
if [ ! -d pygen ]; then
  mkdir pygen
fi
cp -p *2x2*_32bpp.png pygen/
rm pygen/house2x2_warehouse_32bpp.png
rm pygen/house2x2_superstore_32bpp.png
building_shapeproc.py 4 temperate
building_baseshapeproc.py 4 temperate
building_shapeproc.py 4 temperate True
building_baseshapeproc.py 4 temperate True
custom_dither.py
mask_tiles.py pygen/house2x2_warehouse house2x2_warehouse_tilemask.png 4
mask_tiles.py pygen/house2x2_warehouse_snow house2x2_warehouse_tilemask.png 4
mask_tiles.py pygen/ground2x2_warehouse_base ground2x2_warehouse_tilemask.png 4
mask_tiles.py pygen/house2x2_superstore house2x2_superstore_tilemask.png 4
mask_tiles.py pygen/house2x2_superstore_snow house2x2_superstore_tilemask.png 4
mask_tiles.py pygen/ground2x2_superstore_base ground2x2_superstore_tilemask.png 4
mask_tiles.py pygen/house2x2_skyscraper house2x2_skyscraper_tilemask.png 4
mask_tiles.py pygen/house2x2_skyscraper_snow house2x2_skyscraper_tilemask.png 4
mask_tiles.py pygen/ground2x2_skyscraper_base ground2x2_skyscraper_tilemask.png 4
cd pygen
custom_dither.py
cd ../../..

cd ..

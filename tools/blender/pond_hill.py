"""Beth's pond at the very end of the finale: Dr Gneiss's mountain has sat down and become a hill.

    /Applications/Blender.app/Contents/MacOS/Blender -b -P tools/blender/pond_hill.py

Runs kettle_pond.py with RLP_FINALE=1 and RLP_HILL=1. Writes art/renders/pond_finale_hill.png and .json;
tools/layout.py copies it to game/rooms/pond_finale/props/bg_pond_finale_hill.png.
"""
import os
import runpy

os.environ["RLP_FINALE"] = "1"
os.environ["RLP_HILL"] = "1"
runpy.run_path(os.path.join(os.path.dirname(__file__), "kettle_pond.py"), run_name="__main__")

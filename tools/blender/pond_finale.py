"""Beth's pond for the finale: the kettle pond with Dr Gneiss's walking mountain behind it.

    /Applications/Blender.app/Contents/MacOS/Blender -b -P tools/blender/pond_finale.py

Runs kettle_pond.py with RLP_FINALE=1. Writes art/renders/pond_finale.png and .json.
"""
import os
import runpy

os.environ["RLP_FINALE"] = "1"
runpy.run_path(os.path.join(os.path.dirname(__file__), "kettle_pond.py"), run_name="__main__")

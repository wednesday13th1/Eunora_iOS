"""Export the source Quicksand variable font's named 300 instance for the menu.
Requires fonttools[brotli]. Existing 400–700 TTFs are preserved.
Usage: python scripts/instantiate-web-light-font.py FRONTEND_CHECKOUT
"""
import sys
from pathlib import Path
from fontTools.ttLib import TTFont
from fontTools.varLib.instancer import instantiateVariableFont
source=Path(sys.argv[1])/'src/fonts/quicksand-latin-wght-normal.woff2'
font=instantiateVariableFont(TTFont(source),{'wght':300},inplace=False,updateFontNames=True)
assert font['name'].getDebugName(6)=='QuicksandLight-Light'
font.flavor=None
font.save(Path(__file__).resolve().parent.parent/'Eunora/Resources/Quicksand-normal-300.ttf')

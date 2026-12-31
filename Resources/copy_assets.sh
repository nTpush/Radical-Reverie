#!/bin/bash
set -e
SRC="$SRCROOT"
DST="$TARGET_BUILD_DIR/$UNLOCALIZED_RESOURCES_FOLDER_PATH"

# Keep the App Icon asset catalog in sync with the single source of truth.
if [ -f "$SRC/assets/icons/AppIcon_1024.png" ]; then
  cp "$SRC/assets/icons/AppIcon_1024.png" "$SRC/Resources/Assets.xcassets/AppIcon.appiconset/AppIcon_1024.png"
fi

mkdir -p "$DST/data" "$DST/assets/fonts" "$DST/assets/root_glyphs" \
         "$DST/assets/objects" "$DST/assets/decor" "$DST/assets/icons/ui" \
         "$DST/assets/images" "$DST/docs"

cp "$SRC/content.json" "$DST/"
cp "$SRC/design.json" "$DST/"
cp "$SRC/data/wubi86_3500.json" "$DST/data/"
cp "$SRC/data/keys_86.json" "$DST/data/"
cp "$SRC/data/quiz_cards.json" "$DST/data/"
cp "$SRC/data/root_glyphs.json" "$DST/data/"
cp "$SRC/assets/fonts/wubi-lex-etymon-v5.otf" "$DST/assets/fonts/"
# UIAppFonts 从 Bundle 根目录注册字体
cp "$SRC/assets/fonts/wubi-lex-etymon-v5.otf" "$DST/"
cp "$SRC/assets/root_glyphs/"*.png "$DST/assets/root_glyphs/"
cp "$SRC/assets/objects/"*.png "$DST/assets/objects/"
cp "$SRC/assets/decor/"*.png "$DST/assets/decor/"
cp "$SRC/assets/icons/ui/"*.png "$DST/assets/icons/ui/"
cp "$SRC/assets/images/app_background.jpg" "$DST/assets/images/"
cp "$SRC/docs/privacy.html" "$DST/docs/"

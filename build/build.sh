#!/bin/bash
# Builds the Apple chip DMG on Linux. Run it from anywhere; results land in work/.
# Needs node, python3 and mkfs.hfsplus (hfsprogs), plus these two tools:
#   RCODESIGN  path to rcodesign (github.com/indygreg/apple-platform-rs)
#   LIBDMG     build folder of github.com/mozilla/libdmg-hfsplus
set -e
: "${RCODESIGN:?set RCODESIGN}" "${LIBDMG:?set LIBDMG}"
ROOT=$(cd "$(dirname "$0")/.." && pwd); mkdir -p "$ROOT/work"; cd "$ROOT/work"
[ -f package.json ] || npm init -y >/dev/null
npm i --silent @electron/packager @fontsource-variable/jost@5 @fontsource-variable/caveat@5
rm -rf src out stage; cp -r "$ROOT/mac-app" src

# Put the fonts into the page, and add the strip that drags the window
ROOT="$ROOT" python3 - <<'P'
import base64,os
r=os.environ['ROOT'];f=lambda n:base64.b64encode(open(f'node_modules/@fontsource-variable/{n}/files/{n}-latin-wght-normal.woff2','rb').read()).decode()
s=open(r+'/source.html').read().replace('__FONT__',f('jost')).replace('__HAND__',f('caveat'))
open(r+'/index.html','w').write(s)
s=s.replace('</style>','#grip{position:fixed;inset:0 0 auto;height:36px;z-index:3;-webkit-app-region:drag}\n</style>',1).replace('</main>','<div id="grip"></div></main>',1)
open('src/index.html','w').write(s)
P

cat > pack.mjs <<'J'
import {packager} from '@electron/packager';
await packager({dir:'src',out:'out',overwrite:true,platform:'darwin',arch:'arm64',electronVersion:'45.8.2',electronZipDir:process.env.ELECTRON_ZIPS,name:'Tear-off calendar',
 appBundleId:'app.tearoffcalendar.desktop',appCategoryType:'public.app-category.productivity',icon:'../build/icon.icns',prune:false,quiet:true});
J
node pack.mjs
mkdir stage; cp -a "out/Tear-off calendar-darwin-arm64/Tear-off calendar.app" stage/
"$RCODESIGN" sign "stage/Tear-off calendar.app"
ln -s /Applications stage/Applications; cp "$ROOT/build/Read me first.txt" stage/
rm -f app.hfs; truncate -s $(( $(du -sm stage | cut -f1) + 40 ))M app.hfs
mkfs.hfsplus -v "Tear-off calendar" app.hfs
"$LIBDMG/hfs/hfsplus" app.hfs --symlinks clone_link addall stage /
"$LIBDMG/dmg/dmg" -c lzma -l 9 dmg app.hfs Tear-off-calendar-Apple-chip.dmg

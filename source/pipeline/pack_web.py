"""Build a self-contained, same-origin browser distribution using Godot 4.8.
Run after a Web export named Lingshui.html (exclude large, streamed map resources).
The output directory is a dedicated /play folder under the public site.
"""
from pathlib import Path
import argparse,gzip,json,hashlib,shutil,re
src=Path(__file__).resolve().parent
art=src.parent/'game/art'
p=argparse.ArgumentParser()
p.add_argument('godot_export',type=Path)
p.add_argument('output',type=Path)
p.add_argument('--shell-only',action='store_true')
args=p.parse_args()
inbox=args.godot_export
out=args.output
chunks=out/'data'
chunks.mkdir(parents=True,exist_ok=True)
BITE=4*1024**2
def sha(data):
 return hashlib.sha256(data).hexdigest()
def pack(file,name=None,compress=False):
 data=file.read_bytes()
 payload=gzip.compress(data,compresslevel=6,mtime=0) if compress else data
 if len(payload)>=len(data):payload=data;compress=False
 assert not compress or gzip.decompress(payload)==data
 entries=[]
 for i in range(0,len(payload),BITE):
  part=payload[i:i+BITE]
  tag=sha(part)
  dest=chunks/(tag[:32]+'.bin')
  if not dest.exists() or dest.read_bytes()!=part:dest.write_bytes(part)
  entries.append([tag,len(part)])
 return {'name':name or file.relative_to(art).as_posix(),'size':len(data),'gzip':compress,'parts':entries}
mf=out/'maps.json'
if not args.shell_only:
 manifest={'core':[pack(inbox/('Lingshui.'+ext),ext,True) for ext in ['wasm','pck']]}
 for folder in ['bridge','stadium','library']:
  manifest[folder]=[pack(art/folder/(n+'.lsc')) for n in ['ground','clearance','quadrangle']]
 manifest['grounds']=[pack(art/(n+'.lsc')) for n in ['overview','walk','sky_floor','groves','details']+['line%d'%i for i in range(6)]]+[pack(art/'sky_shadow.png')]
 mf.write_text(json.dumps(manifest,separators=(',',':'))+'\n')
 for worklet in inbox.glob('Lingshui.*.worklet.js'):shutil.copyfile(worklet,out/worklet.name)
 js=(inbox/'Lingshui.js').read_text()
 needle='loadPromise = preloader.loadPromise(`${loadPath}.wasm`, size, true);'
 assert js.count(needle)==1
 js=js.replace(needle,"loadPromise = window.LingshuiMaps.wasmResponse();")
 (out/'Lingshui.js').write_text(js)
 keep={k[0][:32] for group in manifest.values() for file in group for k in file['parts']}
 for f in chunks.glob('*.bin'):
  if re.fullmatch(r'[0-9a-f]{32}',f.stem) and f.stem not in keep:f.unlink()
else:
 manifest=json.loads(mf.read_text())
totals={g:sum(n for f in data for h,n in f['parts']) for g,data in manifest.items()}
print({k:round(n/1e6,2) for k,n in totals.items()})
media=out.parent/'media'
media.mkdir(exist_ok=True)
for n in ['icon.png','title.png','ch0.jpg','ch1.jpg','ch2.jpg','ch3.jpg']:shutil.copyfile(art/n,media/n)
for f in (src/'web').glob('*'):
 if f.suffix not in ('.css','.js','.html'):continue
 data=f.read_text().replace('__CORE_MB__',str(round(totals['core']/1e6))).replace('__MANIFEST__',sha(mf.read_bytes())[:10])
 (out/f.name).write_text(data)

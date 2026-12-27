"""Restore the 21 large maps shared with the web release. Python 3.9+, standard library."""
from pathlib import Path
import hashlib,json,re,sys
base=Path(__file__).resolve().parent
web=base.parent/'docs/play'
art=base/'game/art'
allow={f'{district}/{kind}.lsc' for district in ('bridge','stadium','library') for kind in ('quadrangle','ground','clearance')}
allow.update(f'{file}.lsc' for file in ('details','groves','overview','sky_floor','walk'))
allow.update(f'line{n}.lsc' for n in range(6))
allow.add('sky_shadow.png')
def check(ok,reason):
    if not ok:raise RuntimeError(reason)
def sha(data):
    return hashlib.sha256(data).hexdigest()
def main():
    if not (web/'maps.json').is_file():
        if all((art/f).is_file() for f in allow):
            print('Standalone project already contains all map files.');return
        sys.exit('Clone the whole main branch including docs/play, or download the standalone Godot project ZIP.')
    manifest=json.loads((web/'maps.json').read_text(encoding='utf-8'))
    files=[f for key in ('bridge','stadium','library','grounds') for f in manifest[key]]
    check(len(files)==len(allow) and {f['name'] for f in files}==allow,'Unexpected map list')
    for f in files:
        path=art/f['name']
        check(not path.is_symlink() and art.resolve() in path.resolve().parents,'Invalid map path')
        check(not f['gzip'],'Unexpected compression')
        path.parent.mkdir(exist_ok=True,parents=True)
        pieces=[]
        for digest,count in f['parts']:
            check(re.fullmatch('[a-f0-9]{64}',digest),'Invalid asset ID')
            part=(web/'data'/(digest[:32]+'.bin')).read_bytes()
            check(sha(part)==digest and len(part)==count,'Invalid part '+digest[:32]+'.bin')
            pieces.append(part)
        blob=b''.join(pieces)
        check(len(blob)==f['size'],'Invalid size for '+path.name)
        if path.exists():
            check(path.read_bytes()==blob,'Local map differs. Back it up first: '+str(path))
        else:
            path.write_bytes(blob)
        print('OK',f['name'],len(blob))
    print('Ready. Import game/project.godot in Godot 4.8.')
if __name__=='__main__':main()

# Heightfield-derived clearance for first person motion and grid pathfinding.
from pathlib import Path
import numpy as np, zlib, os
from scipy import ndimage as nd
path=Path(__file__).resolve().parents[1]/"game/art"
terrain=np.frombuffer(zlib.decompress((path/'ground.lsc').read_bytes()),dtype='<f4').reshape(2304,1536).copy()
z,x=np.ogrid[-96:96:1/12,-64:64:1/12]
# Landing steps rise over one metre, individual risers are walkable.
stairs=(abs(x)<11.86)&(z>-66.2)&(z<-57.71)
slope=np.clip((-z-58.02)*.47,0,1.09)
bad=(terrain<-.58)|(terrain>np.where(stairs,1.38,.335))
# Keep the memorial plinth and public buildings out of bounds.
bad|=(abs(x-.847)<12.52)&(abs(z-10.58)<12.21)
bad|=(x<-54.)|(x>54.)|(z<-65.55)|(z>78.6)
bad|=stairs&(abs(x)>11.32)&(z<-59.)
walk=nd.maximum_filter(bad.astype('B'),size=9)
# Flowerbeds contain islands inaccessible from the plaza. Do not spawn or route there.
islands,count=nd.label(walk==0)
connected=islands[1152-22*12,768]
assert connected and (islands==connected).sum()>1_200_000
walk=np.uint8(islands!=connected)
# The obstacle texture is independent of the visual meshes, so player and AI query exactly the same surface.
(path/'clearance.lsc').write_bytes(zlib.compress(walk.tobytes()))
from PIL import Image
Image.fromarray(np.uint8(255*(1-walk))).resize((512,768)).save(Path(os.environ["W"])/'previews/free.png')
maptex=Image.fromarray(np.uint8((1-walk)*230)).resize((768,1152))
mapout=Image.new('RGBA',maptex.size,'white')
mapout.putalpha(maptex)
mapout.save(path/'plan.png')

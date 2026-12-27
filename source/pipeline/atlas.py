"""Game-scale locator, same local-space indices as the walking sampler."""
from roam import *
db=json.load(open(W/'sky'/'index.json'))
def compute():
 grid=Terrain();terrain=grid.base
 solid=np.frombuffer(zlib.decompress((OUT/'walk.lsc').read_bytes()),'<u2').reshape(SIZE,SIZE)
 ok=solid<32768
 raw=np.load(W/'walkraw.npz')
 base=raw['base']
 height=(solid&32767)/128.
 water=raw['water']
 def render(i):
  rec=next(row for row in db if row[0]==i)
  m=np.array(rec[3])
  f=np.load(W/'sky'/(str(i)+'.npz'))
  pos=f['pos']@m[:3,:3].T+m[:3,3]
  grid.raster(pos[f['tri']],terrain)
 road=np.zeros_like(terrain)
 for i in (4,5,6):
  terrain.fill(-5);render(i)
  road[terrain>0]=[.15,.24,.45][i-4]
 terrain.fill(-5)
 for i in (0,1,2):render(i)
 col=np.zeros((SIZE,SIZE,3),'f')
 col[:]=[17,35,46]
 col+=np.clip(height*.46,0,29)[:,:,None]*np.array([.3,.53,.34],dtype='f')
 col[ok]+=np.array([14,31,24])
 col+=np.array([104.,115.,118.],dtype='f')*road[:,:,None]
 bldg=(base-terrain>2.88)&(base>5.)
 col[bldg]=[100,126,136]
 col[nd.maximum_filter(bldg,size=5)&~bldg]=[109,141,152]
 col[(water>height-.15)&(water>0)]=[30,106,134]
 col[ok&(raw['deck']>0)]=[126,142,152]
 img=Image.fromarray(col.clip(0,255).astype('B')).resize((1536,1536),Image.Resampling.LANCZOS)
 img.save(OUT/'atlas.png')
if __name__=='__main__':compute()

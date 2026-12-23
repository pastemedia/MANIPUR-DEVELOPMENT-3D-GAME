"""Run from project root after fetching DataMeet Admin2 and Terrarium tiles (README)."""
from PIL import Image,ImageDraw
import numpy as np,json
from scipy.ndimage import gaussian_filter
z,x=np.mgrid[-135:135.01:.75,-135:135.01:.75]
lon=93.90+x/101
lat=24.7-z/111
u=((lon+180)/360*512-386)*256
v=((1-np.arcsinh(np.tan(np.deg2rad(lat)))/np.pi)*256-217)*256
tiles=np.vstack([np.hstack([np.array(Image.open(f'/tmp/dem/{i}-{j}.png'))[:,:,:3] for i in range(386,393)]) for j in range(217,223)])
r,g,b=tiles[v.astype(int),u.astype(int)].astype(float).transpose(2,0,1)
h=gaussian_filter(r*256+g+b/256-32768,.65).clip(0,4095).astype(int)
mask=Image.new("L",h.shape)
coords=json.load(open('/tmp/m.json'))['features'][0]['geometry']['coordinates'][0]
ImageDraw.Draw(mask).polygon([(180+(a-93.9)*101/.75,180+(24.7-b)*111/.75) for a,b in coords],255)
print(h.min(),h.max(),h[180,180],mask.getbbox())
Image.fromarray(np.stack([h//256,h%256,np.array(mask)],axis=2).astype('uint8')).save('art/relief.png')

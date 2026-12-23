from PIL import Image
import numpy as np
from scipy.ndimage import gaussian_filter,map_coordinates
z,x=np.mgrid[-135:135.01:.1875,-135:135.01:.1875]
lon=93.9+x/101
lat=24.7-z/111
u=((lon+180)/360*512-386)*256
v=((1-np.arcsinh(np.tan(np.deg2rad(lat)))/np.pi)*256-217)*256
tile=np.vstack([np.hstack([np.array(Image.open(f'/tmp/dem/{i}-{j}.png'))[:,:,:3] for i in range(386,393)]) for j in range(217,223)])
h=map_coordinates(tile[:,:,0]*256.+tile[:,:,1]-32768,[v-.5,u-.5],order=3)
dy,dx=np.gradient(gaussian_filter(h,1.1))
l=(1+.006*dx-.004*dy)/(1+.00005*(dx*dx+dy*dy))**.5
rng=np.random.default_rng(87)
tone=np.clip((h-817)/400,0,1)
forest=np.clip((h-1400)/1400,0,1)
noise=rng.normal(0,1,h.shape)
t=np.array([146,154,91])+(tone[:,:,None]*[-87,-51,-36])+forest[:,:,None]*[65,30,32]
t*=np.clip(l+.03*noise,.53,1.35)[:,:,None]
Image.fromarray(np.clip(t,0,255).astype('uint8')).save('art/highlands.jpg',quality=96)

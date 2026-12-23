"""Build a colour-corrected and shaded satellite atlas, plus state-scale terrain."""
from PIL import Image
import numpy as np
from scipy.ndimage import gaussian_filter,map_coordinates
import subprocess
subprocess.run(['gdalwarp','-overwrite','-t_srs','EPSG:4326','-te','93.408','24.38','94.072','25.018','-ovr','0','-ts','3520','3520','-r','bilinear','/tmp/imphal.tif','/tmp/valley.tif'],check=True)
sat=Image.open('/tmp/valley.tif').convert('RGB')
sat.thumbnail((3520,3520))
sat.resize((560,560)).save('/tmp/check.jpg')
a=np.array(sat).astype(np.float32)
# Warm dry-season fields, cooler forest shadow and moderate haze removal.
a=(a-[36,36,36])*[1.18,1.23,1.08]+[28,40,32]
Image.fromarray(a.clip(0,255).astype('uint8')).save('art/valley.jpg',quality=95,subsampling=0)

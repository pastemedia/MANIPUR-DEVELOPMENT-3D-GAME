import numpy as np
from PIL import Image
a=np.array(Image.open('/tmp/eastcrop.tif')).astype('float32')
a=(a-[36,36,36])*[1.18,1.23,1.08]+[28,40,32]
Image.fromarray(a.clip(0,255).astype('uint8')).save('art/east.jpg',quality=94)

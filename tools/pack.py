import struct,numpy as np
with open('art/osm.bin','rb') as f,open('art/atlas.bin','wb') as out:
 while header:=f.read(8):
  n,k=struct.unpack('<II',header)
  out.write(header)
  out.write(f.read(n*12))
  a=np.frombuffer(f.read(n*12),'<f4').reshape(-1,3)
  out.write(np.column_stack((a,np.ones(n,'<f4'))).tobytes())

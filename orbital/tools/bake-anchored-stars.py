from PIL import Image
from scipy.ndimage import gaussian_filter,maximum_filter,distance_transform_edt
import numpy as np
from io import BytesIO
from functools import lru_cache
import gzip

@lru_cache(maxsize=1)
def extract(data):
    im=np.array(Image.open(BytesIO(data)).convert('RGB'),dtype=np.float32)
    weight=np.array([.2126,.7152,.0722],dtype=np.float32)
    lum=im@weight
    bg=gaussian_filter(lum,2,mode=('nearest','wrap'))
    detail=lum-bg
    peaks=(detail==maximum_filter(detail,3,mode=('nearest','wrap'))) & (detail>9)
    sy,sx=np.nonzero(peaks)

    h,w=lum.shape
    xx=np.zeros(len(sx)); yy=xx.copy(); ss=xx.copy()
    for j in [-1,0,1]:
     for i in [-1,0,1]:
      v=np.maximum(0,detail[np.clip(sy+j,0,h-1),(sx+i)%w])
      xx+=i*v; yy+=j*v; ss+=v
    cx=sx+.5+xx/ss; cy=sy+.5+yy/ss
    rgb=np.maximum(0, im[sy,sx]-gaussian_filter(im,(2,2,0),mode=('nearest','wrap','nearest'))[sy,sx])
    # Fit per-anchor compact angular radius from baseline second moments, separating the vicinity halo.
    spread=np.zeros(len(sx))
    for j in range(-2,3):
     for i in range(-2,3):
      v=np.maximum(0,detail[np.clip(sy+j,0,h-1),(sx+i)%w])
      spread+=(i*i+j*j)*v
    radius=np.sqrt(np.clip(spread/ss,.6,5.))*1.25
    radius=1.07+np.rint(np.clip((radius-1.07)/.15,0,7))*.15
    # Narrow the fitted energy lobe, retaining the existing extended wings/nebula.
    energy=np.zeros((len(sx),3),np.float64)
    res=im.copy()
    # Remove only the positive source above original neighboring halo levels.
    # A monotone core window prevents an artificial annular depression.
    halo=np.zeros_like(rgb)
    for j,i in [(-3,0),(3,0),(0,-3),(0,3),(-2,-2),(-2,2),(2,-2),(2,2)]:
     halo+=im[np.clip(sy+j,0,h-1),(sx+i)%w]/8

    for j in range(-3,4):
     for i in range(-3,4):
      u=(sx+i)%w; v=np.clip(sy+j,0,h-1)
      d=(sx+i+.5-cx)**2+(sy+j+.5-cy)**2
      removed=np.maximum(0,res[v,u]-halo)*np.clip((7-d)/4,0,1)[:,None]
      removed=np.maximum(0,removed)
      energy+=removed
      np.subtract.at(res,(v,u),removed)
    nebula=BytesIO()
    Image.fromarray(np.rint(res).clip(0,255).astype('uint8')).save(nebula,format='JPEG',quality=86,subsampling=0,optimize=True)
    cx0=(cx/2).astype(int)%(w//2);cy0=(cy/2).astype(int).clip(0,h//2-1)
    table=np.zeros((h//2,w//2),np.int32)
    order=np.argsort(rgb@weight)
    table[cy0[order],cx0[order]]=order+1

    tile=np.concatenate([table[:,-4:],table,table[:,:4]],axis=1)
    idx=distance_transform_edt(tile==0,return_distances=False,return_indices=True)
    anchor=tile[tuple(idx)][:,4:-4]-1
    Y,X=np.indices(table.shape)
    dx=(cx[anchor]-(X*2+1)+w/2)%w-w/2
    dy=cy[anchor]-(Y*2+1)
    valid=(abs(dx)<4)&(abs(dy)<4)
    qx=np.rint((dx+4)*8).clip(0,63).astype('uint32')
    qy=np.rint((dy+4)*8).clip(0,63).astype('uint32')
    peak=energy/(radius[:,None]**2)
    natural=np.maximum(0,im[sy,sx]-halo)
    wide=2.7
    lo=(energy@weight)/wide**2
    hi=peak@weight
    # Calibrate per-anchor peak response for footprint filtering; the two lobes
    # still divide the same extracted total, leaving the residual atlas untouched.
    core_signal=natural@weight
    projected_gain=np.interp(core_signal,[10.,65.,180.],[1.27,1.29,1.34])
    fraction=np.clip((core_signal*projected_gain-lo)/np.maximum(.001,hi-lo),0,1)
    ratio=np.rint(fraction*15).clip(0,15).astype('uint32')
    # Companded linear intensity; retaining RGB ratios near the noise floor.
    color=np.rint(np.sqrt(peak[anchor]/512)*[31,15,15]).clip(0,31).astype('uint32')
    size=np.rint((radius[anchor]-1.07)/.15).clip(0,7).astype('uint32')
    word=qx | qy<<6 | color[:,:,0]<<12 | color[:,:,1]<<17 | color[:,:,2]<<21 | size<<25 | ratio[anchor]<<28
    word=np.where(valid,word,0).astype('uint32')
    # Preserve every descriptor; store a row-major bitmask and four byte planes.
    packed=word.astype('<u4').view('uint8').reshape(-1,4)
    occupied=word.reshape(-1)!=0
    mask=np.packbits(occupied,bitorder='little')
    planes=packed[occupied].T
    return nebula.getvalue(), gzip.compress(mask.tobytes()+planes.tobytes(),compresslevel=9,mtime=0)

def bake(data):
    return extract(data)[0]

def bake_descriptors(data):
    return extract(data)[1]

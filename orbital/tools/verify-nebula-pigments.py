"""Exercise the procedural sky in GLES without providing any image or star buffers."""
from pathlib import Path
import re,sys
import numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter, maximum_filter, binary_fill_holes, label as components
root=Path(__file__).resolve().parent.parent
h=(root/'tools/render-rack-material-proof.py').read_text().split('root,atlas=map',1)[0].replace('W=H=32','W,H=384,720')
exec(h)
s=(root/'src/sky_art.w').read_text().split('f64[37] packet=[',1)[1].split('];',1)[0]
packet=[float(x) for x in s.split(',')]
path='web/shaders/exterior-sky-airglow-exteriorSky-1.glsl'
src=(root/path).read_text().split('vec3 orbitalMoon',1)[0]
assert not any(x in src for x in ('texture(', 'textureLod(', 'textureGrad(', 'texelFetch('))
src=re.sub(r'\{\{sky:(\d+):(\d+):(\d+)\}\}',lambda m:','.join(f'{x:.{int(m[3])}f}' for x in packet[int(m[1]):int(m[1])+int(m[2])]),src)
vert=shader(0x8b31,b'''#version 300 es
void main(){vec2 uv=vec2((gl_VertexID<<1)&2,gl_VertexID&2);gl_Position=vec4(uv*2.-1.,0.,1.);}
''')
frag='''#version 300 es
precision highp float;
out vec4 pix;
uniform vec3 camera;
'''+src+'''
void main(){
 vec2 uv=gl_FragCoord.xy/vec2(384.,720.)-.5;
 float lon=camera.x,lat=camera.y;
 vec3 C=vec3(sin(lon)*cos(lat),sin(lat),-cos(lon)*cos(lat));
 vec3 R=normalize(cross(C,vec3(0.,1.,0.)));
 vec3 U=cross(R,C);
 vec3 ray=normalize(C+R*(uv.x*camera.z)+U*(uv.y*camera.z*1.875));
 pix=vec4(orbitalStars(ray),1.);
}
'''
def link(fragment):
 program=G.glCreateProgram();G.glAttachShader(program,vert);G.glAttachShader(program,shader(0x8b30,fragment.encode()));G.glLinkProgram(program);check('Program',program,0x8b82)
 return program
program=link(frag)
assert 'return sky+(1.-sky)*foreground;' in frag
without_foreground=link(frag.replace('return sky+(1.-sky)*foreground;','return sky;'))
shadow='float transmission=exp(-1.21*visibleSide*(mainDepth+.79*forkDepth)-.51*rearVein);'
assert shadow in frag
without_dust=link(frag.replace(shadow,'float transmission=1.;'))
integration='vec3 unresolved=unresolvedTint*(1.-fade)*skyDensity*peak;'
assert integration in frag
only_resolved=link(frag.replace(integration,'vec3 unresolved=vec3(0.);'))
G.glViewport(0,0,W,H)
def render(view,variant=program):
 G.glUseProgram(variant)
 G.glUniform3f(G.glGetUniformLocation(variant,b'camera'),*view)
 G.glDrawArrays(4,0,3);rows=np.empty((H,W,4),np.uint8)
 G.glReadPixels(0,0,W,H,0x1908,0x1401,f.from_buffer(rows))
 assert not G.glGetError()
 return rows[::-1,:,:3].copy()

comparisons=[]
integration_by_view={}
for label,view,range_ in (
    ('portrait beside the moon',(1.18,.605,.82),(28,52)),
    ('zoom beside the moon',(1.18,.605,.29),(48,83)),
    ('wide beside the moon',(1.18,.605,1.45),(20,39)),
):
 pixels=render(view)
 assert np.array_equal(pixels,render(view)), 'same view must reproduce the same sky'
 assert not np.array_equal(pixels,render((view[0]+.03,*view[1:]))), 'sky must follow camera rotation'
 rgb=pixels.astype(float); g=rgb@np.array([.2126,.7152,.0722])
 detail=g-gaussian_filter(g,2)
 peaks=np.count_nonzero((detail==maximum_filter(detail,3))&(detail>8))
 print(label,'luminance',round(g.mean(),2),'bright percentile',round(np.quantile(g,.99),2),'resolved points',peaks)
 assert range_[0]<g.mean()<range_[1] and np.quantile(g,.99)>150
 assert np.count_nonzero(np.min(pixels,axis=2)>=250)<.012*g.size, 'stellar peaks must not turn the core white'
 assert peaks>5500
 diffuse=render(view,without_foreground).astype(float)@np.array([.2126,.7152,.0722])
 cloud=diffuse>np.quantile(diffuse,.85)
 contrast=g-diffuse
 front=np.count_nonzero(cloud&(contrast>32)&(contrast==maximum_filter(contrast,3)))
 assert front>35, (label,front)
 # Remove attenuation only: actual shadows must have extended connected
 # structure, but must not darken most of the view or affect nearby stars.
 unobscured=render(view,without_dust).astype(float)@np.array([.2126,.7152,.0722])
 occlusion=unobscured-g
 rifts,count=components(occlusion>10)
 sizes=np.bincount(rifts.ravel())[1:]
 assert count and sizes.max()>.0015*g.size, (label,count,sizes.max(initial=0))
 assert np.count_nonzero(occlusion>10)<.20*g.size, label
 assert occlusion.min()>=-1., label
 # Look for false holes *without* the dust. Threshold at several local
 # levels after discarding pixel-scale stars; enclosed pockets should
 # not be large enough to alter the underlying silhouette.
 smooth_light=gaussian_filter(unobscured,4)
 upper=np.quantile(smooth_light,.96)
 for level in (.45,.55,.65):
  bright=smooth_light>level*upper
  hollow=binary_fill_holes(bright)&~bright
  pocket_labels,nh=components(hollow)
  parts=np.bincount(pocket_labels.ravel())[1:]
  assert parts.max(initial=0)<.0020*g.size, (label,level,nh,parts.max(initial=0))
 print(label,'largest connected dust vein',int(sizes.max()),'pixels')
 print(label,'visible foreground peaks over bright dust',front)
 # Isolate subpixel stars. They must add a locally concentrated field,
 # not a flat wash across the camera or another sky texture.
 integrated=g-render(view,only_resolved).astype(float)@np.array([.2126,.7152,.0722])
 assert integrated.min()>=-1.
 integration_by_view[label]=np.quantile(integrated,.90)
 if not label.startswith("zoom"):
  assert integration_by_view[label]>3.0
  assert integration_by_view[label]>3.*np.quantile(integrated,.30)
 print(label,'unresolved light 90th percentile',round(np.quantile(integrated,.90),2))
 comparisons.append(pixels)
assert integration_by_view["wide beside the moon"]>integration_by_view["zoom beside the moon"]+3.
# Actual world directions along the galactic plane, including the seam
# opposite the front. Zoom in the rear too: it must not be an empty sky.
weights=np.array([.2126,.7152,.0722])
galaxy=np.array(packet[20:29]).reshape(3,3).T
axis=np.array([.03,.87,.49]);axis/=np.linalg.norm(axis)
core=np.array([.98,.02,-.18]);core/=np.linalg.norm(core)
tangent=np.cross(axis,core);tangent/=np.linalg.norm(tangent)
plane_core=np.cross(tangent,axis)
def sky_camera(t, latitude=0., zoom=.65):
 q=np.cos(t)*plane_core+np.sin(t)*tangent+latitude*axis
 ray=np.linalg.solve(galaxy,q);ray/=np.linalg.norm(ray)
 return np.arctan2(ray[0],-ray[2]),np.arcsin(ray[1]),zoom
sectors=[]
for i,t in enumerate(np.linspace(-np.pi,np.pi,13)[:-1]):
 in_plane=render(sky_camera(t),without_foreground).astype(float)@weights
 out_of_plane=render(sky_camera(t,.76),without_foreground).astype(float)@weights
 center=np.s_[H//3:2*H//3,W//3:2*W//3]
 density=float(np.mean(in_plane[center])-np.mean(out_of_plane[center]))
 sectors.append(density)
 assert density>9., (i,t,density)
print('360-degree galactic density by 30-degree sector',np.round(sectors,1).tolist())
assert np.mean(sectors[5:8])>1.45*np.mean(sectors[:2]+sectors[-2:])
rear=render(sky_camera(np.pi,0.,.31))
rear_diffuse=render(sky_camera(np.pi,0.,.31),without_foreground).astype(float)@weights
contrast=rear.astype(float)@weights-rear_diffuse
assert np.count_nonzero((contrast==maximum_filter(contrast,3))&(contrast>38))>70
seam_left=render(sky_camera(np.pi-.012),without_foreground).astype(float)@weights
seam_right=render(sky_camera(-np.pi+.012),without_foreground).astype(float)@weights
assert abs(np.mean(seam_left)-np.mean(seam_right))<5.
print('Rear zoom preserves foreground points; anti-core seam is continuous')
if len(sys.argv)==2:
 Image.fromarray(np.concatenate(comparisons,axis=1)).save(sys.argv[1])
 image=Path(sys.argv[1])
 sectors_rgb=[render(sky_camera(t)) for t in (0.,np.pi/2,np.pi,-np.pi/2)]
 Image.fromarray(np.concatenate(sectors_rgb,axis=1)).save(image.with_stem(image.stem+'-turn'))
 Image.fromarray(rear).save(image.with_stem(image.stem+'-rear-zoom'))

# Isolate only the added large gas bodies. Their emission has independent
# silhouettes and the cool shoulder survives beside the warm structures.
effect='              +.30*gasComplex'
assert effect in frag
without_complexes=link(frag.replace(effect,''))
def gas_light(view):
 return render(view).astype(float)-render(view,without_complexes).astype(float)
delta=gas_light((1.18,.605,1.45))
weights=np.asarray([.2126,.7152,.0722])
light=delta@weights
regions,_=components(gaussian_filter(light,3)>8)
areas=np.bincount(regions.ravel())[1:]
assert np.count_nonzero(areas>.005*light.size)>=3, areas
warm=gas_light((.75,.605,1.45))
cool=gas_light((2.1,.605,1.45))
hue=lambda rays: (rays[rays@weights>4,0]-rays[rays@weights>4,2]).mean()
assert hue(warm)>4 and hue(cool)<-1
assert np.max(np.abs(gas_light((4.1,.605,1.45))))<=1, 'front gas must not stamp copies on the rear band'
print('Independent broad gas structures and warm/cool dominance pass without a sky image')

# Resolve the fine gas cells independently from the angular spine and stars.
fine_lobes='+gastips*(pinkLobes*vec3(.195,.121,.074)+purpleLobes*vec3(.080,.071,.176))'
assert fine_lobes in frag
without_fine_lobes=link(frag.replace(fine_lobes,''))
local=(render((1.18,.605,.24)).astype(float)-
       render((1.18,.605,.24),without_fine_lobes).astype(float))@weights
rear_local=(render(sky_camera(np.pi,0.,.31)).astype(float)-
            render(sky_camera(np.pi,0.,.31),without_fine_lobes).astype(float))@weights
assert np.count_nonzero(local>3)>.10*local.size and np.max(np.abs(rear_local))<=1
edges=local-gaussian_filter(local,5)
assert np.count_nonzero(edges>2)>.03*local.size and np.count_nonzero(edges< -2)>.018*local.size
print('Zoom resolves clumped gas cells with irregular edges; rear sky is unchanged')

# Attribute the outer forms to this term rather than the existing bright
# ridge: the new contribution must separate into multiple localized bodies
# both wide and zoomed, including on the cool shoulder, but not repeat aft.
star_term='.23*knotCloud'
cloud_term='+.49*knotLight*gasComplex'
assert star_term in frag and cloud_term in frag
without_shoulders=link(frag.replace(star_term,'0.').replace(cloud_term,''))
for label,view in [('portrait',(1.18,.605,.82)),('zoom',(1.18,.605,.29)),
                   ('cool shoulder',(2.1,.605,.65)),('rear',sky_camera(np.pi,0.,.31))]:
 shoulder=(render(view).astype(float)-render(view,without_shoulders).astype(float))@weights
 diffuse=gaussian_filter(shoulder,3)
 regions,_=components(diffuse>1.0)
 areas=np.bincount(regions.ravel())[1:]
 if label=='rear':
  assert np.max(np.abs(shoulder))<=1
 else:
  assert np.max(diffuse)>8 and np.count_nonzero(areas>20)>=3, (label,areas)
 print('Distinct gas shoulder knots',label,int(np.count_nonzero(areas>20)))

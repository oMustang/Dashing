from PIL import Image
import random
from pathlib import Path
p=Path(__file__).resolve().parents[1]/'assets/game/surfaces';p.mkdir(parents=True,exist_ok=True)
r=random.Random(44)
grid=[[r.uniform(-13,13) for _ in range(8)] for _ in range(8)]
def dirt(x,y):
 fx=x/16;fy=y/16;i=int(fx);j=int(fy);u=fx-i;v=fy-j
 a=grid[j%8][i%8]*(1-u)+grid[j%8][(i+1)%8]*u
 b=grid[(j+1)%8][i%8]*(1-u)+grid[(j+1)%8][(i+1)%8]*u
 return int(a*(1-v)+b*v)
for kind in ['concrete','brick','steel','wood']:
 im=Image.new('RGB',(128,128));pix=im.load()
 for y in range(128):
  for x in range(128):
   noise=r.randint(-11,11)
   grime=dirt(x,y)
   if kind=='concrete':base=(113,112,102);noise+=grime
   elif kind=='brick':
    row=y//24;xx=(x+(32 if row%2 else 0))%64
    base=(135,124,99) if y%24<3 or xx<3 else (166+(row%3)*4,148,113)
    noise+=grime
   elif kind=='steel':
    base=(97,109,98)
    if r.random()<.06 or (x%43<3 and y%35>18):base=(125,82,52)
    noise+=grime
   else:
    base=(113,90,62);noise+=int(9*__import__('math').sin(x*.8+__import__('math').sin(y*.08)))
   pix[x,y]=tuple(max(0,min(255,c+noise)) for c in base)
 im.save(p/(kind+'.png'),optimize=True)

"""Convert assets/icon.ico into an AMD64 COFF resource for Go's Windows linker.
Uses only Python's standard library. Run from the repository root.
"""
from pathlib import Path
import struct as s
ico=Path('assets/icon.ico').read_bytes()
zero,kind,n=s.unpack_from('<HHH',ico)
assert zero==0 and kind==1 and n>0
icons=[]; group=bytearray(s.pack('<HHH',0,1,n))
for i in range(n):
    w,h,colors,res,planes,bits,size,off=s.unpack_from('<BBBBHHII',ico,6+i*16)
    data=ico[off:off+size]; assert len(data)==size
    icons.append(data)
    group.extend(s.pack('<BBBBHHIH',w,h,colors,res,planes,bits,size,i+1))
resources={3:{i+1:v for i,v in enumerate(icons)},14:{1:bytes(group)}}
blob=bytearray(); relocs=[]
def reserve(n):
    off=len(blob);blob.extend(b'\0'*n);return off
def put(off,fmt,*v):s.pack_into(fmt,blob,off,*v)
def directory(items):
    off=reserve(16+8*len(items));put(off+14,'<H',len(items))
    for i,(ident,child) in enumerate(sorted(items.items())):
        if isinstance(child,dict):dest=directory(child)|0x80000000
        else:
            dest=reserve(16); off_data=reserve(len(child));blob[off_data:off_data+len(child)]=child
            while len(blob)%4:blob.append(0)
            put(dest,'<IIII',off_data,len(child),0,0);relocs.append(dest)
        put(off+16+i*8,'<II',ident,dest)
    return off
assert directory({typ:{i:{1033:data} for i,data in entries.items()} for typ,entries in resources.items()})==0
raw=60; rp=raw+len(blob); sp=rp+10*len(relocs)
header=s.pack('<HHIIIHH',0x8664,1,0,sp,1,0,0)
section=s.pack('<8sIIIIIIHHI',b'.rsrc\0\0\0',0,0,len(blob),raw,rp,0,len(relocs),0,0x40300040)
rel=b''.join(s.pack('<IIH',o,0,3) for o in relocs)
sym=s.pack('<8sIhHBB',b'.rsrc\0\0\0',0,1,0,3,0)
Path('icon_windows_amd64.syso').write_bytes(header+section+blob+rel+sym+s.pack('<I',4))

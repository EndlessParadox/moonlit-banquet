"""Prepare three local, UTF-8 named ZIPs and validate every entry against its source.

Usage from the repository root: python tools/package.py [win art source]
The exported player and art archive must already exist when packaging those targets.
"""
from __future__ import annotations
import hashlib
from pathlib import Path
from zipfile import ZipFile, ZIP_DEFLATED, ZIP_STORED
import sys

ROOT=Path(__file__).resolve().parents[1]
PACKS={
    'win':('魔女夜宴_Windows_x64.zip','魔女夜宴'),
    'art':('魔女夜宴_角色三视图与模型.zip','魔女夜宴_角色设定集'),
    'source':('魔女夜宴_Godot工程.zip','魔女夜宴_源码')
}
EXCLUDED={'.git','.godot','.import','__pycache__','saves','build-tools','.codex'}
JUNK={'.tmp','.bak','.log','.pyc','.sav','.pyo','.dat'}
COPY_AS_IS={'.mp4','.png','.jpg','.jpeg','.webp','.woff2','.zip'}
BLOCK=2**20

def gather(base:Path):
    for p in sorted(base.rglob('*')):
        rel=p.relative_to(ROOT)
        if p.is_symlink() or not p.is_file() or not p.resolve().is_relative_to(ROOT):
            continue
        if EXCLUDED.intersection(rel.parts) or p.suffix.lower() in JUNK:
            continue
        if p.name.lower() in {'thumbs.db','desktop.ini','.ds_store','.env'}:
            continue
        yield p

def files(key:str):
    if key=='win':
        base=ROOT/'dist'
        for name in ['魔女夜宴.exe','魔女夜宴.pck','兼容模式.cmd','动作演示.cmd','面部表情.cmd','玩法说明.txt','licenses/Godot-COPYRIGHT.txt','licenses/Godot-LICENSE.txt','licenses/MaShanZheng-OFL.txt']:
            yield base/name,name
    elif key=='art':
        base=ROOT/'archive'
        for folder in ['三视图','头部三视图','透明底','建模参考','原画三视图','头像','面部特写','模型','转台','设定','脸型对照','面部表情','动作演示']:
            ext={'模型':'glb','转台':'webp','动作演示':'webp'}.get(folder,'png')
            pages=sorted((base/folder).glob('*.'+ext))
            count={'转台':6,'设定':2,'建模参考':16,'原画三视图':16,'脸型对照':16}.get(folder,30)
            if len(pages)!=count:
                raise ValueError(f'{folder} should have {count} files')
            for page in pages:
                yield page,page.relative_to(base).as_posix()
        for name in ['阅读说明.txt','角色清单.csv','全员图鉴.png','面部索引_00.png','面部索引_35.png','面部索引_90.png','index.html']:
            yield base/name,name
        for name in ['灰烬.png','辉月.png','森语.png','暮鸦.png','版本脸型对照.png','脸型转面对照.mp4','下颌截面测量.csv']:
            yield base/'版本对照'/name, '版本对照/'+name
        if (base/'全员动作展示.mp4').exists():
            yield base/'全员动作展示.mp4','全员动作展示.mp4'
    elif key=='source':
        for name in ['README.md','数值与配装.md','验证记录.md','.gitattributes','.gitignore']:
            yield ROOT/name,name
        for d in ['game','licenses','tools','source/art','source/facial','source/windows']:
            for path in gather(ROOT/d):
                yield path,path.relative_to(ROOT).as_posix()
    else:
        raise ValueError(key)

def digest(source):
    h=hashlib.sha256()
    while block:=source.read(BLOCK):
        h.update(block)
    return h.hexdigest()

def checksum(path):
    with path.open('rb') as f:
        return digest(f)

def package(key):
    name,folder=PACKS[key]
    dest=ROOT/name
    tmp=dest.with_suffix('.zip.tmp')
    source=list(files(key))
    data={}
    with ZipFile(tmp,mode='w',compression=ZIP_DEFLATED,compresslevel=5) as z:
        for p,rel in source:
            if not p.is_file() or p.stat().st_size<1 or not p.resolve().is_relative_to(ROOT):
                raise ValueError(f'Missing or empty file {p}')
            arcname=f'{folder}/{rel}'
            if arcname in data:
                raise ValueError(arcname)
            data[arcname]=checksum(p)
            z.write(p,arcname,compress_type=ZIP_STORED if p.suffix.lower() in COPY_AS_IS else ZIP_DEFLATED)
    with ZipFile(tmp,mode='r') as z:
        if z.namelist()!=list(data):
            raise ValueError('name table mismatch')
        for entry in z.infolist():
            with z.open(entry) as item:
                if digest(item)!=data[entry.filename]:
                    raise ValueError('content mismatch '+entry.filename)
    tmp.replace(dest)
    print(f'OK  {name}    {len(source)} files    {dest.stat().st_size/2**20:.2f} MiB',flush=True)

if __name__=='__main__':
    for target in sys.argv[1:] or PACKS:
        package(target)
    totals=[f'{checksum(ROOT/name)}  {name}\n' for name,_ in PACKS.values() if (ROOT/name).is_file()]
    (ROOT/'发布校验_SHA256.txt').write_text(''.join(totals),encoding='utf-8',newline='\n')

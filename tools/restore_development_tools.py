#!/usr/bin/env python3
"""Verify/restore the curated development tools and design packet (Python 3.9+)."""
import argparse, hashlib, json, shutil, zipfile
from pathlib import Path, PurePosixPath
ROOT=Path(__file__).resolve().parents[1]
MANIFEST=ROOT/'manifests/archives/development-tools-and-design.json'
CATALOG=ROOT/'manifests/archives/catalog.json'
def digest(b):
    return hashlib.sha256(b).hexdigest()
def hash_file(p):
    h=hashlib.sha256()
    with p.open('rb') as f:
        for block in iter(lambda:f.read(1024*1024),b''):h.update(block)
    return h.hexdigest()
def safe_relative(name):
    if not isinstance(name,str) or not name: raise ValueError('Empty path')
    r=PurePosixPath(name)
    if r.is_absolute() or '\\' in name or ':' in name or any(p in ('','.','..') for p in name.split('/')):
        raise ValueError('Unsafe archive path: '+name)
    return Path(*r.parts)
def safe_target(dest,name):
    dest=dest.resolve();p=(dest/safe_relative(name)).resolve()
    if dest not in p.parents:raise ValueError('Target outside requested directory')
    return p
def main():
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument('--archive',type=Path,required=True)
    group=ap.add_mutually_exclusive_group(required=True)
    group.add_argument('--verify-only',action='store_true')
    group.add_argument('--dest',type=Path)
    a=ap.parse_args()
    cat=json.loads(CATALOG.read_text('utf8'))
    rec=next(i for i in cat['archive_contents'] if i['class']=='development-tools-and-design')
    if a.archive.stat().st_size!=rec['size'] or hash_file(a.archive)!=rec['sha256']:raise ValueError('Archive size or SHA-256 mismatch')
    rows=json.loads(MANIFEST.read_text('utf8'))['entries']
    packaged=[r for r in rows if r['status'] in ('stored-original','stored-redacted')]
    assert len(packaged)==404
    with zipfile.ZipFile(a.archive) as z:
        members=z.namelist()
        if len(set(members))!=len(members):raise ValueError('Duplicate ZIP entry')
        if z.testzip() is not None:raise ValueError('Bad ZIP CRC')
        if z.read('manifest.json')!=MANIFEST.read_bytes():raise ValueError('Archive manifest mismatch')
        want=set(r['stored_path'] for r in packaged)|{'CATEGORY_README.md','manifest.json'}
        assert set(members)==want
        for row in packaged:
            name=row['stored_path'];safe_relative(name)
            data=z.read(name)
            if len(data)!=row['stored_bytes'] or digest(data)!=row['stored_sha256']:raise ValueError('Member verification failed: '+name)
            if a.dest:
                t=safe_target(a.dest,name)
                if t.exists() and (not t.is_file() or hash_file(t)!=row['stored_sha256']):raise FileExistsError('Refusing to overwrite different bytes: '+name)
        if a.dest:
            a.dest.mkdir(parents=True,exist_ok=True)
            for row in packaged:
                name=row['stored_path'];t=safe_target(a.dest,name)
                if t.exists():continue
                t.parent.mkdir(parents=True,exist_ok=True)
                with z.open(name) as src,t.open('xb') as out:shutil.copyfileobj(src,out,1024*1024)
                if hash_file(t)!=row['stored_sha256']:raise ValueError('Restore verification failed: '+name)
        print(('Restored' if a.dest else 'Verified'),len(packaged),'files. No historic script executed; all excluded entries left untouched.')
if __name__=='__main__':main()

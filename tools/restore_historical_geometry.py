#!/usr/bin/env python3
"""Verify/restore curated historical Godot code, vegetation resources and map terrain-grid data."""
import argparse,json,hashlib,zipfile
from pathlib import Path,PurePosixPath
SHA='3454a87c3fdc80803453594ab337735a340a43f21ac0d5deee261a4e0635aae5'
SIZE=19329380
def digest(b):return hashlib.sha256(b).hexdigest()
def path(root,name):
 p=PurePosixPath(name)
 if p.is_absolute() or '\\' in name or ':' in name or any(x in ('','.','..') for x in name.split('/')):raise ValueError('unsafe path')
 root=root.resolve();dst=(root/Path(*p.parts)).resolve()
 if root not in dst.parents:raise ValueError('escaping root')
 return dst
def main():
 ap=argparse.ArgumentParser(description=__doc__)
 ap.add_argument('--archive',type=Path,required=True)
 g=ap.add_mutually_exclusive_group(required=True);g.add_argument('--verify-only',action='store_true');g.add_argument('--dest',type=Path)
 a=ap.parse_args()
 if a.archive.stat().st_size!=SIZE or digest(a.archive.read_bytes())!=SHA:raise ValueError('archive size/hash mismatch')
 with zipfile.ZipFile(a.archive) as z:
  assert z.testzip() is None and len(set(z.namelist()))==len(z.namelist())
  m=json.loads(z.read('extra-source-manifest.json'));assert m['schema']==1
  rows=[r for r in m['entries'] if r['status'] in ('stored','same_sha')]
  external=[r for r in m['entries'] if r['status']=='covered_by_companion']
  for r in rows:
   name=r['member'] if r.get('original_sha256') else r['path']
   b=z.read(r['member'])
   if digest(b)!=r['sha256'] or len(b)!=r['bytes']:raise ValueError('bad member '+r['member'])
   if a.dest:
    dst=path(a.dest,name)
    if dst.exists() and (not dst.is_file() or digest(dst.read_bytes())!=r['sha256']):raise FileExistsError('Refusing overwrite '+name)
  if a.dest:
   for r in rows:
    name=r['member'] if r.get('original_sha256') else r['path'];dst=path(a.dest,name)
    if dst.exists():continue
    dst.parent.mkdir(parents=True,exist_ok=True)
    with dst.open('xb') as f:f.write(z.read(r['member']))
    assert digest(dst.read_bytes())==r['sha256']
  print(('Restored' if a.dest else 'Verified'),len(rows),'locally recovered paths;',len(external),'companion paths recorded. No historic code executed.')
if __name__=='__main__':main()

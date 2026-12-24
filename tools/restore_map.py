#!/usr/bin/env python3
"""Verify and restore the *new* files and local SHA aliases in the map-history ZIP.
Covered-by-companion entries are intentionally left to existing runtime/art/history archives.
Filtered measurement logs are restored with .filtered.txt suffix, not over original logs.
"""
import argparse,zipfile,json,hashlib,shutil
from pathlib import Path,PurePosixPath
p=argparse.ArgumentParser()
p.add_argument('--archive',type=Path,required=True)
p.add_argument('--dest',type=Path)
p.add_argument('--verify-only',action='store_true')
a=p.parse_args()
if not a.verify_only and not a.dest:p.error('--dest or --verify-only required')
def digest(b):return hashlib.sha256(b).hexdigest()
def path(root,name):
 rel=PurePosixPath(name)
 if rel.is_absolute() or '..' in rel.parts or '\\' in name or ':' in name:raise ValueError('unsafe target')
 root=root.resolve();f=(root/Path(*rel.parts)).resolve()
 if not f.is_relative_to(root):raise ValueError('target escapes root')
 return f
with zipfile.ZipFile(a.archive) as z:
 assert z.testzip() is None
 m=json.loads(z.read('MAP_SOURCE_MANIFEST.json'))
 passed=0;external=0
 for row in m['entries']:
  if row['status']=='covered-by-companion':
   external+=1;continue
  b=z.read(row['entry'])
  if digest(b)!=row['packaged_sha256'] or len(b)!=row['packaged_bytes']:raise RuntimeError('Hash/size mismatch '+row['path'])
  if not a.verify_only:
   name=row['path']+('.filtered.txt' if row['entry'].endswith('.filtered.txt') else '')
   f=path(a.dest,name)
   if f.exists():
    if not f.is_file() or digest(f.read_bytes())!=row['packaged_sha256']:raise FileExistsError('Refusing overwrite '+name)
   else:
    f.parent.mkdir(parents=True,exist_ok=True)
    with f.open('xb') as dst:dst.write(b)
    if digest(f.read_bytes())!=row['packaged_sha256']:raise RuntimeError('Restore verification failed '+name)
  passed+=1
 print(('Verified' if a.verify_only else 'Restored'),passed,'locally recoverable paths;',external,'companion paths identified by prior manifest. No private path strings are reconstructed.')

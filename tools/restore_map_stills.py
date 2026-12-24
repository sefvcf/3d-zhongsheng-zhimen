#!/usr/bin/env python3
"""Restore individual independent map still archives; never overwrite a different project file."""
import argparse,hashlib,json,zipfile,shutil
from pathlib import Path,PurePosixPath
def hash_file(p):
 h=hashlib.sha256()
 with p.open('rb') as f:
  for b in iter(lambda:f.read(1024*1024),b''):h.update(b)
 return h.hexdigest()
def target(root,n):
 p=PurePosixPath(n)
 if not n or p.is_absolute() or '\\' in n or ':' in n or any(x in ('','.','..') for x in n.split('/')):raise ValueError('unsafe archived path')
 root=root.resolve();d=(root/Path(*p.parts)).resolve()
 if root not in d.parents:raise ValueError('outside explicit destination')
 return d
def main():
 p=argparse.ArgumentParser(description=__doc__)
 p.add_argument('--catalog',type=Path,required=True)
 p.add_argument('--archive-dir',type=Path,required=True)
 p.add_argument('--asset',action='append',help='Exact map-stills-*.zip; repeat to select. Default all map still archives in catalogue.')
 g=p.add_mutually_exclusive_group(required=True);g.add_argument('--verify-only',action='store_true');g.add_argument('--dest',type=Path);g.add_argument('--list',action='store_true')
 a=p.parse_args();m=json.loads(a.catalog.read_text('utf8'));assert m['schema']==1
 records=[x for x in m['assets'] if x['category'].startswith('map-stills-') and x['name'].startswith('map-stills-') and x['name'].endswith('.zip')]
 names={x['name']:x for x in records};assert len(records)==len(names)
 if a.list:
  for n,x in names.items():print(n,x['size'],'bytes')
  return
 if a.asset and any(x not in names for x in a.asset):p.error('Unknown archive, choose --list')
 records=[x for x in records if not a.asset or x['name'] in a.asset]
 verified=[]
 for x in records:
  f=target(a.archive_dir,x['name'])
  if f.stat().st_size!=x['size'] or hash_file(f)!=x['sha256']:raise ValueError('bad archive '+f.name)
  with zipfile.ZipFile(f) as z:
   if z.testzip() is not None:raise ValueError('bad ZIP CRC')
   j=json.loads(z.read('manifest.json'));assert j['format']=='map-stills-v1' and j['asset']==f.name
   rows=j['members'];assert set(z.namelist())=={r['path'] for r in rows}|{'manifest.json'} and len(z.namelist())==len(rows)+1
   for r in rows:
    n=r['path'];data=z.read(n)
    if len(data)!=r['bytes'] or hashlib.sha256(data).hexdigest()!=r['sha256']:raise ValueError('member mismatch')
    if a.dest:
     dst=target(a.dest,n)
     if dst.exists() and (not dst.is_file() or hash_file(dst)!=r['sha256']):raise FileExistsError('Will not overwrite '+n)
   verified.append((f,rows))
  print('verified',f.name,len(rows),'files',flush=True)
 if a.dest:
  for f,rows in verified:
   with zipfile.ZipFile(f) as z:
    for row in rows:
     dst=target(a.dest,row['path'])
     if dst.exists():
      if hash_file(dst)!=row['sha256']:raise FileExistsError('Will not overwrite '+row['path'])
      continue
     dst.parent.mkdir(parents=True,exist_ok=True)
     with z.open(row['path']) as src,dst.open('xb') as out:shutil.copyfileobj(src,out,1024*1024)
     if hash_file(dst)!=row['sha256']:raise ValueError('restored bytes mismatch')
 print('VERIFIED',len(verified),'archives',sum(len(rows) for _,rows in verified),'original paths')
if __name__=='__main__':main()

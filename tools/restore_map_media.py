#!/usr/bin/env python3
"""Restore audited historical map videos or original image ZIPs from lossless release parts."""
import argparse,hashlib,json,os,re,shutil
from pathlib import Path,PurePosixPath
ROOT=Path(__file__).resolve().parents[1]
def relative(name):
 if not isinstance(name,str) or not name or '\\' in name or ':' in name or any(x in ('','.','..') for x in name.split('/')):
  raise ValueError('unsafe path in manifest')
 r=PurePosixPath(name)
 if r.is_absolute():raise ValueError('absolute path in manifest')
 return Path(*r.parts)
def beneath(root,name):
 dest=(root/relative(name)).resolve()
 if root not in dest.parents:raise ValueError('path escapes destination')
 return dest
def sha(p):
 h=hashlib.sha256()
 with p.open('rb') as f:
  for block in iter(lambda:f.read(1024*1024),b''):h.update(block)
 return h.hexdigest()
def validate_source(source,parts):
 name=source.get('restore_name',source['path']);relative(name)
 h=hashlib.sha256();offset=0
 for part in source['parts']:
  asset=part['asset']
  if '/' in asset or relative(asset).name!=asset:raise ValueError('unexpected nested asset name')
  p=beneath(parts,asset)
  assert part['offset']==offset and part['bytes']>0
  if p.stat().st_size!=part['bytes']:raise ValueError('part length mismatch '+asset)
  local=hashlib.sha256()
  with p.open('rb') as f:
   for block in iter(lambda:f.read(1024*1024),b''):
    local.update(block);h.update(block)
  if local.hexdigest()!=part['sha256']:raise ValueError('part hash mismatch '+asset)
  offset+=part['bytes']
 if offset!=source['bytes'] or h.hexdigest()!=source['sha256']:raise ValueError('combined bytes mismatch '+name)
 return name
def main():
 p=argparse.ArgumentParser(description=__doc__)
 p.add_argument('--manifest',type=Path,required=True)
 p.add_argument('--parts-dir',type=Path,required=True)
 p.add_argument('--source',action='append',help='Exact relative video path or archive restore_name; repeat to restore a subset')
 g=p.add_mutually_exclusive_group(required=True)
 g.add_argument('--list',action='store_true')
 g.add_argument('--verify-only',action='store_true')
 g.add_argument('--dest',type=Path)
 a=p.parse_args()
 d=json.loads(a.manifest.read_text('utf8'));assert d['format']==1 and d['repo']=='sefvcf/3d-zhongsheng-zhimen'
 assert d['release_id']==495644478 and d['tag']=='media-history-2026-12-24'
 records=d['sources'];names={x.get('restore_name',x['path']):x for x in records};assert len(names)==len(records)
 if a.list:
  for name,record in names.items():print(name,record['bytes'],'bytes',len(record['parts']),'assets')
  return
 if a.source and any(name not in names for name in a.source):p.error('Unknown source; use --list')
 selected=[x for x in records if not a.source or x.get('restore_name',x['path']) in a.source]
 parts=a.parts_dir.resolve()
 done=[]
 for record in selected:
  name=validate_source(record,parts)
  if a.dest:
   dst=beneath(a.dest.resolve(),name)
   if dst.exists() and (not dst.is_file() or sha(dst)!=record['sha256']):raise FileExistsError('Will not overwrite '+name)
  print('Verified',name,record['bytes'],flush=True);done.append((name,record))
 if a.dest:
  for name,record in done:
   dst=beneath(a.dest.resolve(),name)
   if dst.exists():continue
   dst.parent.mkdir(parents=True,exist_ok=True)
   # Exclusive creation, never overwrite caller files.
   with dst.open('xb') as out:
    for part in record['parts']:
     with beneath(parts,part['asset']).open('rb') as f:shutil.copyfileobj(f,out,1024*1024)
   if sha(dst)!=record['sha256']:raise ValueError('restored output did not verify '+name)
   print('Restored',name,flush=True)
 print('Verified original SHA-256 for',len(done),'source artifacts; all files remain in the selected folder.')
if __name__=='__main__':main()

#!/usr/bin/env python3
import argparse,hashlib,json,os,zipfile
from pathlib import Path
def hash_stream(f):
 h=hashlib.sha256()
 for b in iter(lambda:f.read(1024*1024),b''):h.update(b)
 return h.hexdigest()
def sha(p):
 with p.open('rb') as f:return hash_stream(f)
def main():
 ap=argparse.ArgumentParser(description='Verify/recombine historical Qinglan-470 atlas.')
 ap.add_argument('--directory',type=Path,default=Path('.'))
 ap.add_argument('--verify-only',action='store_true');a=ap.parse_args();d=a.directory.resolve()
 m=json.loads((d/'Qinglan470-SplitManifest.json').read_text('utf8'))
 assert m['version']==1 and m['original']['name']=='Qinglan-470.zip'
 h=hashlib.sha256();size=0
 for i,p in enumerate(m['parts'],1):
  name=f'Qinglan-470.zip.part{i:03d}';assert p['filename']==name
  f=d/name
  if f.stat().st_size!=p['size'] or sha(f)!=p['sha256']:raise ValueError('bad part '+name)
  with f.open('rb') as src:
   for b in iter(lambda:src.read(1024*1024),b''):h.update(b);size+=len(b)
 assert size==m['original']['size'] and h.hexdigest()==m['original']['sha256']
 print('Verified complete ZIP',size,h.hexdigest())
 if a.verify_only:return
 dst=d/m['original']['name']
 if dst.exists():
  if not dst.is_file() or sha(dst)!=m['original']['sha256']:raise FileExistsError('Different ZIP already exists')
 else:
  tmp=d/(dst.name+'.reconstructing')
  with tmp.open('xb') as out:
   for p in m['parts']:
    with (d/p['filename']).open('rb') as f:
     for b in iter(lambda:f.read(1024*1024),b''):out.write(b)
  assert tmp.stat().st_size==size and sha(tmp)==m['original']['sha256']
  if dst.exists():raise FileExistsError('Destination appeared during restore')
  os.rename(tmp,dst)
 with zipfile.ZipFile(dst) as z:
  assert z.testzip() is None
  assert {i.filename for i in z.infolist() if not i.is_dir()}=={e['path'] for e in m['members']}
  for e in m['members']:
   with z.open(e['path']) as f:assert hash_stream(f)==e['sha256']
 print('Restored and verified',len(m['members']),'atlas members. Extract to a new folder and open index.html.')
if __name__=='__main__':main()

#!/usr/bin/env python3
"""Restore the exact release ZIPs from the SHA-256 checked binary chunks."""
from pathlib import Path
import argparse,hashlib,json,os
def checkedname(s):
 if not isinstance(s,str) or not s or Path(s).name!=s or "/" in s or "\\" in s or s in {".",".."}:raise ValueError("unsafe manifest entry")
 return s
def stream_archive(entry,srcdir,writer=None):
 total=0;overall=hashlib.sha256()
 for expected,part in enumerate(entry["parts"],1):
  if part["index"]!=expected:raise ValueError("part index order")
  name=checkedname(part["file"]);p=srcdir/name
  if p.stat().st_size!=part["size"]:raise ValueError("part size mismatch: "+name)
  n=0;h=hashlib.sha256()
  with p.open("rb") as f:
   for b in iter(lambda:f.read(1024*1024),b""):
    n+=len(b);h.update(b);overall.update(b)
    if writer:writer.write(b)
  if n!=part["size"] or h.hexdigest()!=part["sha256"]:raise ValueError("part hash mismatch: "+name)
  total+=n
 if total!=entry["size"] or overall.hexdigest()!=entry["sha256"]:raise ValueError("whole archive mismatch: "+entry["file"])
 return total
def main():
 p=argparse.ArgumentParser(description=__doc__)
 p.add_argument("--dir",type=Path,default=Path("."),help="directory containing downloaded parts and manifest")
 p.add_argument("--output",type=Path,default=Path("."),help="directory for original ZIPs (must already exist)")
 p.add_argument("--verify-only",action="store_true",help="stream-check without writing files")
 opts=p.parse_args()
 m=json.loads((opts.dir/"GameplayHistory-SplitManifest.json").read_text(encoding="utf8"))
 if m.get("schema")!=1:raise ValueError("unsupported manifest schema")
 if not opts.verify_only and not opts.output.is_dir():raise ValueError("output directory missing")
 for e in m["archives"]:
  name=checkedname(e["file"])
  if opts.verify_only:
   n=stream_archive(e,opts.dir)
  else:
   dest=opts.output/name
   tmp=opts.output/(name+".rebuilding")
   if dest.exists() or tmp.exists():raise FileExistsError("refusing to overwrite "+name)
   try:
    with tmp.open("xb") as w:n=stream_archive(e,opts.dir,w)
    if dest.exists():raise FileExistsError("destination now exists "+name)
    # Rename is safe because no original destination exists; the only source
    # moved is the file this function created in the explicit output directory.
    os.rename(tmp,dest)
   except BaseException:
    # Leave the partial file for diagnosis rather than deleting any user data.
    raise
  print(f"PASS {name}: {n} bytes, SHA256 {e['sha256']}")
if __name__=="__main__":main()

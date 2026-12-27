"""Exercise the exported game in isolated sessions. Requires Python >= 3.9.
Examples  python3 pipeline/verify_build.py --suite logic
          python3 pipeline/verify_build.py --suite metal --work /path/to/tmp
"""
import argparse, json, os, plistlib, re, subprocess, sys, tempfile, time
from pathlib import Path
root=Path(__file__).resolve().parents[1]
parser=argparse.ArgumentParser(description=__doc__)
parser.add_argument('--app', type=Path, default=root.parent/'凌水·晚点名.app')
parser.add_argument('--work', type=Path, default=None)
parser.add_argument('--suite', choices=['logic','metal','minute','soak','display','live'], default='logic')
parser.add_argument('--match', default='', help='Optional regular expression on case names')
args=parser.parse_args()
work=(args.work or Path(tempfile.mkdtemp(prefix='lingshui-'))).resolve()
for directory in ['previews','logs','tmp']:(work/directory).mkdir(parents=True,exist_ok=True)
plist=plistlib.loads((args.app/'Contents/Info.plist').read_bytes())
program=(args.app/'Contents/MacOS'/plist['CFBundleExecutable']).resolve()
subprocess.run(['codesign','--verify','--strict','--deep',str(args.app)],check=True)
logic=[('checks','--checks','CHECKS')]
for chapter,switch in [('story',''),('bridge',' --radio'),('wind',' --wind'),('finale',' --finale')]:
 for level,mod in [('easy',' --easy'),('normal',''),('hard',' --hard')]:
  logic.append((chapter+'_'+level,'--walkthrough --ordinary'+switch+mod,'CLEAR'))
logic.extend([('two','--walkthrough --ordinary --two','CLEAR'),('one','--walkthrough --ordinary --short','CLEAR')])
for level,mod in [('easy',' --easy'),('normal',''),('hard',' --hard')]:
 logic.extend([('track_'+level,'--lap'+mod,'LAP'),('bus_'+level,'--line'+mod,'LASTBUS')])
logic.extend([('checkpoint','--line --preview','LASTBUS'),('campaign3','--sequence','SEQUENCE'),
 ('waves','--waves --marathon','WAVES'),('coda','--coda','CODA'),('roam','--roam','ROAM'),
 ('campus','--wide --marathon','OPEN'),('hours','--hours','HOURS'),('library','--books','BOOKS'),
 ('equipment','--shots','ACTION'),('details','--details','DETAIL'),('archive','--qa','SCREENS')])
metal=[('hands','--hands --stock','INPUT'),('ui','--qa','SCREENS'),('line','--line --preview','LASTBUS'),
 ('details','--details','DETAIL'),('books','--books','BOOKS'),('late','--coda','CODA'),
 ('roam','--roam','ROAM'),('hours','--hours','HOURS'),('campus','--wide','OPEN'),
 ('models','--model-qa','MODELS'),('weapons','--shots','ACTION'),('relay','--bridge','BRIDGE'),
 ('stadium','--stadium','FIELD'),('lap','--lap','LAP'),('gallery','--gallery','GALLERY')]
minute=[(place,'--soak --minute --'+opt,'SOAK') for place,opt in [('bridge','arch'),('stadium','track'),('avenue','cross'),('atrium','foyer')]]
soak=[('plaza','--soak','SOAK')]
# Native window size from the same automatic sizing rule used by a normal launch.
display=[(place+'_'+level,'--soak --minute --stock'+location+preset,'SOAK')
 for place,location in [('plaza',''),('avenue',' --cross'),('atrium',' --foyer')]
 for level,preset in [('balanced',''),('fine',' --fine'),('economy',' --economy')]]
live=[(chapter,'--stock --walkthrough --ordinary'+flag,'CLEAR')
 for chapter,flag in [('plaza',''),('bridge',' --radio'),('avenue',' --wind'),('stadium',' --finale')]]
logic.append(('voice','--qa --languages','TUNER'))
metal.append(('voice','--qa --languages --stock','TUNER'))
tests={'live':live,'logic':logic,'metal':metal,'minute':minute,'soak':soak,'display':display}[args.suite]
tests=[c for c in tests if re.search(args.match,c[0])]
assert tests, 'No matching cases'
report=[]
print('Output',work,flush=True)
for ident,flags,expected in tests:
 logfile=work/'logs'/f'{args.suite}_{ident}.log'
 command=[str(program)]
 perf=args.suite in {'minute','soak','display'}
 if args.suite=='logic':
  command+=['--headless','--quit-after','6400']
 else:
  command+=['--audio-driver','Dummy']
  if '--stock' not in flags:command+=['--resolution','1600x900']
  if not perf and args.suite!="live":command+=['--quit-after','3000']
 if perf:command=['/usr/bin/time','-l']+command
 command+=['--']+flags.split()
 t=time.monotonic()
 status='timeout'
 print('Begin',args.suite,ident,flush=True)
 with logfile.open('w') as stream:
  try:
   status=subprocess.run(command,env=dict(os.environ,W=str(work)),stdout=stream,stderr=subprocess.STDOUT,timeout=1440 if args.suite=='soak' else 285 if args.suite=='live' else 180).returncode
  except subprocess.TimeoutExpired:pass
 log=logfile.read_text(errors='replace')
 result=re.findall(r'^RESULT .+$',log,re.M)
 failures=re.findall(r'^.*(?:SCRIPT ERROR:|ERROR:|WARNING:|^FAIL |^BAD SITE|^RESULT FAILURE|^RESULT TIMEOUT|^RESULT DEFEAT).+$',log,re.M)
 passed=len(re.findall('^PASS ',log,re.M))
 ok=status==0 and len(result)==1 and result[0].startswith('RESULT '+expected+' ') and not failures
 if perf:ok=ok and 'BENCH_END' in log
 if args.suite=='live':ok=ok and 'RESULT CLEAR people=3 ' in log
 if ident=='campaign3':ok=ok and log.count(' victory sec=')==12
 row=dict(case=ident,flags=flags,ok=ok,expected=expected,passed=passed,seconds=round(time.monotonic()-t,2),exit=status,summary=result,errors=failures[:8])
 report.append(row)
 (work/'logs'/(args.suite+'.json')).write_text(json.dumps(report,ensure_ascii=False,indent=2))
 print(ident,'OK' if ok else 'FAILED',row['seconds'],'s',passed,'assertions',flush=True)
 if not ok:print(failures[:3],log[-450:],flush=True)
print('Total',len(report),'passed',sum(r['ok'] for r in report),'checks',sum(r['passed'] for r in report))
sys.exit(0 if all(r['ok'] for r in report) else 1)

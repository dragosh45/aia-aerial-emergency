"""Run one authorised M1 stage with a persistent command/timing/stdout record.
Example from project root: .venv/bin/python documents/learning_m1/run_m1_stage.py check
This does not run all or touch the held-out AIDER test evaluation.
"""
from pathlib import Path
import argparse,datetime,json,os,subprocess,sys,time
ROOT=Path(__file__).resolve().parents[2]
OUT=ROOT/'results_m1';EVIDENCE=OUT/'run_commands.json'

def main():
 ap=argparse.ArgumentParser();ap.add_argument('stage',choices=['tests','download','check','split','baseline'])
 a=ap.parse_args();(OUT/'logs/stdout').mkdir(parents=True,exist_ok=True)
 cmd=[sys.executable,'-m','pytest','-v'] if a.stage=='tests' else [sys.executable,'main.py',a.stage,'--config','configs/config_m1.yaml']
 if a.stage in ['check','split','baseline']:
  cmd=[sys.executable,'-m','cProfile','-o',str(OUT/f'{a.stage}_calls.prof'),'main.py',a.stage,'--config','configs/config_m1.yaml']
 env=os.environ.copy();env.update({'MPLCONFIGDIR':str(OUT/'.matplotlib'),'PYTHONHASHSEED':'42','OMP_NUM_THREADS':'4','OPENBLAS_NUM_THREADS':'4','VECLIB_MAXIMUM_THREADS':'4'})
 began=datetime.datetime.now(datetime.timezone.utc).isoformat();start=time.perf_counter()
 logfile=OUT/'logs/stdout'/f'{a.stage}_local.log'
 # Append rather than erase a previous failed/retried attempt.
 with logfile.open('a') as log:
  log.write('\nCOMMAND '+repr(cmd)+'\nUTC '+began+'\n');log.flush()
  proc=subprocess.Popen(cmd,cwd=ROOT,env=env,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True,bufsize=1)
  for line in proc.stdout:print(line,end='',flush=True);log.write(line);log.flush()
  code=proc.wait()
 rec={'stage':a.stage,'command':cmd,'cwd':str(ROOT),'started_utc':began,'finished_utc':datetime.datetime.now(datetime.timezone.utc).isoformat(),'wall_seconds':round(time.perf_counter()-start,3),'exit_code':code,'stdout_log':str(logfile.relative_to(ROOT)),'thread_env':{k:env[k] for k in ['OMP_NUM_THREADS','OPENBLAS_NUM_THREADS','VECLIB_MAXIMUM_THREADS','PYTHONHASHSEED']}}
 records=json.loads(EVIDENCE.read_text()) if EVIDENCE.exists() else [];records.append(rec);EVIDENCE.write_text(json.dumps(records,indent=2))
 print('STAGE_RESULT '+json.dumps(rec),flush=True);return code

if __name__=='__main__':raise SystemExit(main())

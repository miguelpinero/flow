"""Compare identical tasks under three Codex configurations."""
import argparse
import json
import os
from pathlib import Path
import subprocess
import tempfile
import time

HERE = Path(__file__).resolve().parent
BASE = 'ddd5c9f2e8f0f2960e1b424048a7a0c3b63c22d2'
CASES = ('adaptive-ready', 'replan', 'four-attempts', 'unchanged-retry',
         'risk', 'budget', 'unattended', 'guided-reject', 'resume-proof', 'regression')


def usage(folder):
    turns = []
    for log in folder.glob('*.log'):
        for line in log.read_text().splitlines():
            try:
                event = json.loads(line)
            except ValueError:
                continue
            if event.get('type') == 'turn.completed' and event.get('usage'):
                turns.append(event['usage'])
    if not turns:
        return None
    return {key: sum(t.get(key, 0) for t in turns) for key in set().union(*turns)}


def run(args, dest, case, variant, skills):
    with tempfile.TemporaryDirectory() as tmp:
        chain = Path(tmp)
        original = HERE / 'chains' / case
        for step in original.glob('step-*.md'):
            prompt = step.read_text()
            if variant == 'bare':
                prompt = prompt.removeprefix('Use the flow skill. ')
            (chain / step.name).write_text(prompt)
        if (original / 'verify.ts').exists():
            (chain / 'verify.ts').write_bytes((original / 'verify.ts').read_bytes())
        env = dict(os.environ, EVAL_CHAIN_DIR=tmp, EVAL_SKILLS=str(skills),
                   EVAL_EFFORT=args.effort, EVAL_ROUND=str(dest.relative_to(HERE / 'results')))
        start = time.monotonic()
        result = subprocess.run([HERE / 'run-chain.sh', case, 'codex:' + args.model],
                                env=env, text=True, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
        dest.mkdir(parents=True, exist_ok=True)
        (dest / 'runner.txt').write_text(result.stdout)
        return dict(case=case, variant=variant, model=args.model, effort=args.effort,
                    seconds=round(time.monotonic()-start, 2), exit_code=result.returncode,
                    usage=usage(dest), artifacts=str(dest), grade=None)


def main(repo=HERE):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--case', action='append', choices=CASES)
    parser.add_argument('--repeat', type=int, default=3)
    parser.add_argument('--model', default='gpt-6.3-astra')
    parser.add_argument('--effort', default='medium')
    parser.add_argument('--execute', action='store_true', help='start paid CLI sessions')
    args = parser.parse_args()
    if args.repeat < 1:
        parser.error('repeat must be positive')
    cases = args.case or CASES
    if len(set(cases)) != len(cases):
        parser.error('use --repeat for repeated cases')
    print(f'{len(cases)*args.repeat*3} chains, {args.model}, effort {args.effort}', flush=True)
    if not args.execute:
        return
    results = HERE / 'results'
    results.mkdir(exist_ok=True)
    target = Path(tempfile.mkdtemp(dir=results, prefix='compare-'))
    print(target, flush=True)
    with tempfile.TemporaryDirectory() as tmp:
        archive = subprocess.check_output(['git', 'archive', BASE, 'skills'], cwd=repo)
        subprocess.run(['tar', '-xf', '-', '-C', tmp], input=archive, check=True)
        variants = [('bare', 'none'), ('v1', Path(tmp)/'skills'), ('v2', HERE.parent/'skills')]
        for i in range(args.repeat):
            for case in cases:
                for variant, skills in variants:
                    dest = target / str(i+1) / case / variant
                    row = run(args, dest, case, variant, skills)
                    with (target/'metrics.jsonl').open('a') as stream:
                        print(json.dumps(row), file=stream)
                    print(case, variant, row['exit_code'], flush=True)
                    if row['exit_code']:
                        raise SystemExit('Runner failed. Inspect artifacts before spending more.')
            variants = variants[1:] + variants[:1]


if __name__ == '__main__':
    main()

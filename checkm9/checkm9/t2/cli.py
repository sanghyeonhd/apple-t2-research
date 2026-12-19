"""checkm9 t2 — optional T2 (T8012) checkm8 / signature-check bypass commands."""
import json


def add_parser(subparsers):
    parser = subparsers.add_parser(
        't2',
        help='T2(T8012) checkm8: DFU 확인, pwn, image4 서명 검사 우회 (checkm8-real t8012-DTS 포트)',
    )
    sub = parser.add_subparsers(dest='t2_command', required=True)
    sub.add_parser('status', help='T2 DFU 장치 상태를 읽기 전용으로 확인')
    pwn = sub.add_parser('pwn', help='checkm8 T8012 익스플로이트를 실행해 pwned DFU로 전환')
    pwn.add_argument('--force', action='store_true', help='이미 PWND 상태라도 exploit 호출을 강제')
    sub.add_parser('sigcheck', help='pwned DFU에 T8012 image4 서명 검사 패치를 적용')
    run = sub.add_parser('run',
                         help='**[강제]** pwn이 필요하면 checkm8을 실행하고 image4 서명 검사 패치를 반드시 적용/검증')
    run.add_argument('--attempts', type=int, default=3, help='실패 시 전체 재시도 횟수 (기본 3)')
    run.add_argument('--force', action='store_true', help='이미 PWND 상태라도 exploit 호출을 강제')
    force = sub.add_parser('force', help='run 과 동일: 강제 적용 (pwn → sigcheck, 검증 포함)')
    force.add_argument('--attempts', type=int, default=3, help='실패 시 전체 재시도 횟수 (기본 3)')
    pongo = sub.add_parser('pongo', help='PongoOS(05ac:4141) USB 장치가 나타날 때까지 읽기 전용으로 대기')
    pongo.add_argument('--timeout', type=float, default=30.0, help='대기 제한 시간(초), 기본 30')
    local = sub.add_parser('local', help='현재 Mac 로컬 T2/iBridge 연결성을 읽기 전용으로 점검')
    local.add_argument('--timeout', type=float, default=20.0, help='수집 제한 시간(초), 기본 20')
    return parser


def main(args):
    try:
        from . import flow
    except ModuleNotFoundError as exc:
        name = getattr(exc, 'name', '') or ''
        print('checkm9 t2: 필요 패키지가 없습니다 (%s). `pip install pyusb` 로 설치하세요.' % name)
        return 2

    command = args.t2_command
    try:
        if command == 'status':
            print(json.dumps(flow.status(), ensure_ascii=False, indent=2))
            return 0
        if command == 'pwn':
            print(json.dumps(flow.pwn(force=getattr(args, 'force', False)),
                             ensure_ascii=False, indent=2))
            return 0
        if command == 'sigcheck':
            print(json.dumps(flow.apply_sigcheck(), ensure_ascii=False, indent=2))
            return 0
        if command in ('run', 'force'):
            attempts = getattr(args, 'attempts', 3)
            force = getattr(args, 'force', False) or command == 'force'
            print(json.dumps(flow.run(attempts=attempts, force=force),
                             ensure_ascii=False, indent=2))
            return 0
        if command == 'pongo':
            print(json.dumps(flow.wait_for_pongo(timeout=args.timeout),
                             ensure_ascii=False, indent=2))
            return 0
        if command == 'local':
            from . import local
            print(json.dumps(local.local_probe(timeout=args.timeout),
                             ensure_ascii=False, indent=2))
            return 0
    except (RuntimeError, OSError) as exc:
        print('checkm9 t2: %s' % exc)
        return 2
    except KeyboardInterrupt:
        print('\n중단했습니다.')
        return 130
    return 2

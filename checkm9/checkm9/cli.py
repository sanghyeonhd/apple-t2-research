import argparse
from datetime import datetime
import json
from pathlib import Path
import re
import sys

from . import __version__
from . import devices, logs
from .privacy import redact
from .report import envelope, save_private, write_bundle


def period(value):
    if not re.fullmatch(r'[1-9]\d{0,3}[mhd]', value):
        raise argparse.ArgumentTypeError('예: 30m, 24h, 7d')
    amount, unit = int(value[:-1]), value[-1]
    if amount * {'m':60,'h':3600,'d':86400}[unit] > 30*86400:
        raise argparse.ArgumentTypeError('최대 30d까지 지정할 수 있습니다')
    return value


def timeout_value(value):
    number = int(value)
    if not 1 <= number <= 120:
        raise argparse.ArgumentTypeError('1~120초 범위로 지정하세요')
    return number


def parser():
    root = argparse.ArgumentParser(prog='checkm9', description='읽기 전용 USB·DFU 장치 인식 및 Apple 복구 로그 분석')
    root.add_argument('--version', action='version', version='checkm9 '+__version__)
    sub = root.add_subparsers(dest='command', required=True)
    for command, help_ in [('scan','현재 USB·DFU 상태'),('logs','복구 로그 분석'),('report','USB와 로그를 HTML·JSON·Markdown으로 저장')]:
        p = sub.add_parser(command, help=help_)
        p.add_argument('--timeout', type=timeout_value, default=45, help='수집 제한 시간(초), 기본 45')
        p.add_argument('--out', type=Path, help='scan/logs: 새 JSON 파일, report: 새 보고서 디렉터리')
        if command != 'report':
            p.add_argument('--json', action='store_true', help='JSON으로 출력')
        if command in ('logs','report'):
            p.add_argument('--last', type=period, default='24h', help='unified log의 시간 범위, 기본 24h')
            choice = p.add_mutually_exclusive_group()
            choice.add_argument('--file', action='append', default=[], help='내보낸 UTF-8 JSON/ndjson/텍스트 로그. 여러 번 지정 가능')
            choice.add_argument('--archive', help='Apple Console에서 내보낸 .logarchive 디렉터리')
    sub.add_parser('sources', help='알려진 로컬 복구 로그 위치 확인')
    from .t2.cli import add_parser as add_t2_parser
    add_t2_parser(sub)
    return root


def print_summary(data):
    if 'usb' in data:
        usb = data['usb']
        print(f"USB 수집: {usb['collection']} · DFU 후보 {usb['dfu_candidates']} · 호스트 내부 {usb['host_internal_devices']}")
        for device in usb['devices']:
            print(f"  [{device['mode']}] {device['name']}  {device['vendor_id']}:{device['product_id']}  {device['location_id'] or ''}")
        print(usb['note'])
    if 'logs' in data:
        found = data['logs']
        print(f"로그 수집: {found['collection']} · 관련 {found['matched_events']}개 · 오류 {found['severities'].get('error',0)}개")
        for observation in found['observations']:
            print('  '+observation)
        for event in found['events'][-8:]:
            print(f"  {event['timestamp'] or '시각 미기록'} [{event['category']}] {event['message'][:220]}")
    for section in ('usb','logs'):
        for source in data.get(section,{}).get('sources',[]):
            if source['status'] != 'ok':
                print(f"  수집 제한: {source['source']} · {source['status']} · {source.get('detail','')}")


def main(argv=None):
    args = parser().parse_args(argv)
    try:
        if args.command == 'sources':
            print(json.dumps(logs.discover(), ensure_ascii=False, indent=2))
            return 0
        if args.command == 't2':
            from .t2.cli import main as t2_main
            return t2_main(args)
        sections = {}
        if args.command in ('scan','report'):
            print('USB 스냅샷을 읽고 있습니다…', file=sys.stderr)
            sections['usb'] = devices.scan(timeout=min(args.timeout,30))
        if args.command in ('logs','report'):
            print(f'Apple 복구 로그를 읽고 있습니다… (수집 제한 {args.timeout}초)', file=sys.stderr)
            sections['logs'] = logs.collect(args.last, args.file, args.archive, args.timeout)
        data = envelope(**sections)
        if args.command == 'report':
            destination = args.out or Path('reports')/datetime.now().strftime('checkm9-%Y%m%d-%H%M%S-%f')
            folder = write_bundle(data, destination)
            print_summary(data)
            print('\n보고서: '+str(folder/'report.html'))
        else:
            serialized = json.dumps(data, ensure_ascii=False, indent=2)+'\n'
            if args.out:
                save_private(args.out.expanduser(), serialized)
            if args.json:
                print(serialized, end='')
            else:
                print_summary(data)
        return 2 if any(value.get('collection') in ('partial','unavailable') for value in sections.values()) else 0
    except (OSError, ValueError) as exc:
        print('checkm9: '+redact(exc), file=sys.stderr)
        return 2
    except KeyboardInterrupt:
        print('\n수집을 중단했습니다.', file=sys.stderr)
        return 130

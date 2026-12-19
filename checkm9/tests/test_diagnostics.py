import csv
import json
from pathlib import Path
import subprocess
import sys
import tempfile
import threading
import unittest
from unittest.mock import patch

from checkm9 import devices, logs
from checkm9.privacy import redact, scrub
from checkm9.report import envelope, html_report, write_bundle
from checkm9.runner import capture, Capture


def event(message, **extra):
    return {'timestamp':'2026-01-01 10:00:00+0900', 'processImagePath':'/System/Library/AMPDevicesAgent',
            'eventMessage':message, **extra}


class DevicesTest(unittest.TestCase):
    def test_internal_t2_is_not_external_dfu(self):
        data={'SPUSBDataType':[{'_name':'T2Bus','host_controller':'AppleUSBVHCIBCE','_items':[
            {'_name':'Apple T2 Controller','vendor_id':'apple_vendor_id','product_id':'0x8233','location_id':'0x80100000','serial_num':'DONT_KEEP'}]}]}
        result=devices.merge_devices([('sp',devices.profiler_devices(data))])
        self.assertEqual(result[0]['mode'],'host_internal')
        self.assertNotIn('DONT_KEEP',json.dumps(result))

    def test_signed_location_matches_profiler_and_array_root(self):
        sp=devices.profiler_devices({'SPUSBDataType':[{'_name':'T2Bus','_items':[
            {'_name':'Internal','vendor_id':'apple_vendor_id','product_id':'0x8233','location_id':'0x80100000'}]}]})
        io=devices.ioreg_devices([{'IORegistryEntryName':'AppleUSBVHCIBCE Root Hub Simulation','idVendor':1452,'idProduct':32775,'IORegistryEntryChildren':[
            {'USB Product Name':'Internal','idVendor':1452,'idProduct':0x8233,'locationID':-2146435072,'USB Serial Number':'SECRET'}]}])
        merged=devices.merge_devices([('system_profiler',sp),('ioreg',io)])
        self.assertEqual(len(merged),1)
        self.assertEqual(merged[0]['location_id'],'0x80100000')
        self.assertEqual(len(merged[0]['sources']),2)

    def test_apple_dfu_does_not_claim_target_model(self):
        d=devices.new_device('Apple Mobile Device (DFU Mode)',1452,0x1227,0x12300000,False,'fixture','USB')
        d=devices.classify(d)
        self.assertEqual(d['mode'],'apple_dfu')
        self.assertEqual(d['target_model'],'unconfirmed')

    def test_same_product_without_location_not_merged(self):
        rows=[devices.new_device('USB',1,2,None,False,'fixture','') for _ in range(2)]
        self.assertEqual(len(devices.merge_devices([('fixture',rows)])),2)

    @patch('checkm9.devices.capture', return_value=Capture('unavailable',error=b'No access'))
    def test_unavailable_sources_are_not_a_clean_negative(self,_):
        self.assertEqual(devices.scan()['collection'],'unavailable')

    @patch('checkm9.devices.capture')
    def test_partial_snapshot(self,mock):
        mock.side_effect=lambda argv,*a: Capture('ok',b'{"SPUSBDataType": []}') if 'system_profiler' in argv[0] else Capture('timeout')
        self.assertEqual(devices.scan()['collection'],'partial')


class LogsTest(unittest.TestCase):
    def test_zero_error_and_http_success_not_errors(self):
        self.assertEqual(logs.classify_message('Restore completed successfully error=0')[0],'completion_record')
        self.assertEqual(logs.classify_message('firmware download HTTP code 200')[1],'info')

    def test_failure_has_priority_over_completed(self):
        self.assertEqual(logs.classify_message('Restore completed with failure')[1],'error')
        self.assertEqual(logs.classify_message('Restore not completed')[1],'error')
        self.assertEqual(logs.classify_message('Restore completed with errors')[1],'error')

    def test_timeout_configuration_is_not_failure(self):
        self.assertEqual(logs.classify_message('firmware timeout=30')[1],'info')
        self.assertEqual(logs.classify_message('Restore timeout')[1],'error')
        self.assertEqual(logs.classify_message('Restore completed, no failures')[0],'completion_record')

    def test_component_completion_not_whole_restore(self):
        self.assertNotEqual(logs.classify_message('component restore completed')[0],'completion_record')

    def test_domains_and_unknown_codes_preserved(self):
        self.assertEqual(logs.error_codes('Restore failed Error Domain=AMRestoreErrorDomain Code=4013'),['4013'])
        self.assertEqual(logs.error_codes('Recovery NSURLErrorDomain Code=-1001'),['-1001'])
        self.assertEqual(logs.error_codes('Restore Error Domain=Example Code=0'),[])

    def test_array_and_ndjson_are_consistent(self):
        row=event('DFU device connected')
        a,_=logs.parse_logs(json.dumps([row]),'fixture',True)
        b,_=logs.parse_logs(json.dumps(row)+'\n','fixture',True)
        self.assertEqual(a,b)

    def test_live_metadata_filter_and_plain_import_provenance(self):
        row=event('Restore failed',processImagePath='/tmp/unrelated')
        self.assertEqual(logs.parse_logs(json.dumps(row),'fixture',True)[0],[])
        imported=logs.parse_logs('2026-01-01 10:00:00 Restore failed','manual')[0]
        self.assertEqual(imported[0]['provenance'],'user_supplied_file')

    def test_malformed_line_and_partial_capture_visible(self):
        text=json.dumps(event('DFU connected'))+'\n{"eventMessage":'
        rows,stats=logs.parse_logs(text,'fixture',True)
        self.assertEqual(len(rows),1)
        self.assertEqual(stats['parse_errors'],1)
        with patch('checkm9.logs.capture',return_value=Capture('timeout',text.encode())):
            result=logs.collect()
        self.assertEqual(result['collection'],'partial')
        self.assertEqual(result['matched_events'],1)

    def test_empty_capture_not_success_record(self):
        result=logs.summarize([],[{'source':'fixture','status':'ok'}])
        self.assertEqual(result['matched_events'],0)
        self.assertNotIn('completion_record',result['categories'])

    def test_error_and_success_both_remain(self):
        lines='\n'.join(json.dumps(event(s)) for s in ('Restore failed error=9999','Restore completed successfully'))
        rows,_=logs.parse_logs(lines,'fixture',True)
        result=logs.summarize(rows,[{'source':'fixture','status':'ok'}])
        self.assertEqual(result['categories']['error'],1)
        self.assertEqual(result['categories']['completion_record'],1)

    def test_large_file_rejected_explicitly(self):
        with tempfile.TemporaryDirectory() as directory:
            path=Path(directory)/'big.log';path.write_text('x'*100)
            with patch('checkm9.logs.MAX_INPUT_BYTES',64):
                result=logs.collect(files=[path])
            self.assertEqual(result['sources'][0]['status'],'too_large')

    def test_bom_and_binary_file_handling(self):
        with tempfile.TemporaryDirectory() as directory:
            path=Path(directory)/'bom.log';path.write_bytes(b'\xef\xbb\xbf'+json.dumps(event('DFU connected')).encode())
            self.assertEqual(logs.collect(files=[path])['matched_events'],1)
            path.write_bytes(b'\xff\x00\x80')
            self.assertEqual(logs.collect(files=[path])['sources'][0]['status'],'unsupported_encoding')


class PrivacyAndOutputTest(unittest.TestCase):
    def test_redaction_and_idempotence(self):
        raw='Restore serial=ABC123456789 ECID=1234567890123456 token="top secret" password=hunter2 user=a@example.invalid /Users/alice/Logs URL=https://example.invalid/f?token=secret Authorization: Bearer secret.jwt.value'
        clean=redact(raw)
        for secret in ('ABC123456789','1234567890123456','top secret','hunter2','a@example.invalid','/Users/alice/','secret.jwt.value'):
            self.assertNotIn(secret,clean)
        self.assertEqual(redact(clean),clean)

    def test_control_codes_removed(self):
        self.assertEqual(redact('\x1b[31mDFU\x1b[0m\x07'),'DFU')

    def test_html_embedded_data_cannot_close_script(self):
        data=envelope(logs={'events':[{'message':'</script><img src=x onerror=alert(1)>'}]})
        html=html_report(data)
        self.assertNotIn('</script><img',html)
        self.assertIn('\\u003c/script',html)

    def test_private_bundle_and_no_overwrite(self):
        with tempfile.TemporaryDirectory() as directory:
            path=Path(directory)/'result'
            write_bundle(envelope(usb={},logs={}),path)
            self.assertEqual((path/'report.json').stat().st_mode & 0o777,0o600)
            with self.assertRaises(FileExistsError):write_bundle(envelope(),path)

    def test_file_import_end_to_end_and_redaction(self):
        fixture=Path(__file__).resolve().parents[1]/'examples/synthetic-recovery.ndjson'
        result=logs.collect(files=[fixture])
        self.assertEqual(result['matched_events'],5)
        text=json.dumps(result)
        for secret in ('SAMPLE123456','sample-secret','sample@example.invalid'):
            self.assertNotIn(secret,text)


class CaptureTest(unittest.TestCase):
    def test_cancel_running_capture(self):
        cancel = threading.Event()
        timer = threading.Timer(0.1, cancel.set)
        timer.start()
        try:
            got = capture([sys.executable, '-c', 'import time; time.sleep(3)'],
                          timeout=2, cancel=cancel)
            self.assertEqual(got.status, 'cancelled')
            self.assertIsNotNone(got.returncode)
        finally:
            timer.cancel()

    def test_byte_limit(self):
        result=capture([sys.executable,'-c','print("x"*10000)'],max_bytes=32)
        self.assertEqual(result.status,'truncated')
        self.assertLessEqual(len(result.output)+len(result.error),32)

    def test_timeout(self):
        result=capture([sys.executable,'-c','import time; time.sleep(2)'],timeout=0.05)
        self.assertEqual(result.status,'timeout')

    def test_keyboard_interrupt_cleans_up_process(self):
        import selectors
        real_popen=subprocess.Popen
        children=[]
        def tracked(*args,**kwargs):
            child=real_popen(*args,**kwargs);children.append(child);return child
        with patch('checkm9.runner.subprocess.Popen',side_effect=tracked), patch.object(selectors.DefaultSelector,'select',side_effect=KeyboardInterrupt):
            with self.assertRaises(KeyboardInterrupt):
                capture([sys.executable,'-c','import time; time.sleep(5)'])
        self.assertIsNotNone(children[0].poll())


if __name__=='__main__':
    unittest.main()

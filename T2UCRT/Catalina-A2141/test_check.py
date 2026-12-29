"""Synthetic devices only. Run with /usr/bin/python3 -I -B test_check.py."""
import runpy
from pathlib import Path
import unittest

checks = runpy.run_path(str(Path(__file__).with_name('check.py')))
identify, layout = checks['identify'], checks['layout']


class Guards(unittest.TestCase):
    def setUp(self):
        self.boot = dict(Internal=True, ParentWholeDisk='disk1')
        self.d = dict(DeviceIdentifier='disk27', TotalSize=1000555581440,
                      WholeDisk=True, Internal=False, DeviceBlockSize=4096,
                      MediaName='Target Disk Mode', BusProtocol='Thunderbolt')
        self.row = dict(DeviceIdentifier='disk27', Size=1000555581440,
                        Content='GUID_partition_scheme', Partitions=[
                            dict(DeviceIdentifier='disk27s1',Content='EFI',Size=314572800),
                            dict(DeviceIdentifier='disk27s2',Content='Apple_APFS',Size=1000240963584)])
        self.v = dict(DeviceIdentifier='disk28s1', Name='Macintosh HD',
                      Roles=[],Locked=False,FileVault=False,Encryption=True,CapacityInUse=729088)
        self.c = dict(ContainerReference='disk28', CapacityCeiling=1000240963584,
                      CapacityFree=1000033058816, Volumes=[self.v],
                      PhysicalStores=[dict(DeviceIdentifier='disk27s2')])

    def test_changed_numbers(self):
        row = identify([self.row],lambda _:self.d)
        self.assertEqual(layout(row,[self.c],self.boot,'before'),('disk27','disk28','disk28s1'))

    def test_wrong_device_or_ambiguous(self):
        for changes in ({'Internal':True},{'BusProtocol':'USB'},{'MediaName':'SSD'},
                        {'WholeDisk':False},{'TotalSize':500277792768}):
            with self.assertRaises(ValueError):
                identify([self.row],lambda _:dict(self.d,**changes))
        for rows in ([], [self.row,self.row]):
            with self.assertRaises(ValueError):
                identify(rows, lambda _:self.d)

    def test_system_in_use_or_new_recovery(self):
        for changes in ({'Roles':['System']},{'Roles':['Data']},{'Locked':True},
                        {'FileVault':True},{'CryptoMigrationOn':True},{'CapacityInUse':500000000}):
            with self.assertRaises(ValueError):
                layout(self.row,[dict(self.c,Volumes=[dict(self.v,**changes)])],self.boot,'before')
        self.c['Volumes'].append({'Roles':['Recovery']})
        with self.assertRaises(ValueError):
            layout(self.row,[self.c],self.boot,'before')

    def test_not_host_or_spanned(self):
        with self.assertRaises(ValueError):
            layout(self.row,[self.c],dict(self.boot,ParentWholeDisk='disk28'),'before')
        self.c['PhysicalStores'].append(dict(DeviceIdentifier='disk0s2'))
        with self.assertRaises(ValueError):
            layout(self.row,[self.c],self.boot,'before')

    def test_installer_separate(self):
        self.c.update(CapacityCeiling=980000002048,CapacityFree=979890000000)
        self.row['Partitions'][1]['Size'] = self.c['CapacityCeiling']
        p = dict(Content='Apple_HFS',Size=20000000000,DeviceIdentifier='disk27s3')
        self.row['Partitions'].append(p)
        with self.assertRaises(ValueError):
            layout(self.row,[self.c],self.boot,'before')
        self.assertEqual(layout(self.row,[self.c],self.boot,'blank')[0],'disk27')
        self.c.update(CapacityCeiling=967000002048,CapacityFree=966890000000)
        self.row['Partitions'][1]['Size'] = self.c['CapacityCeiling']
        p['Size'] = 33100000000
        self.assertEqual(layout(self.row,[self.c],self.boot,'blank')[0],'disk27')
        p['Size'] = 980000002048
        with self.assertRaises(ValueError):
            layout(self.row,[self.c],self.boot,'blank')


if __name__ == '__main__':
    unittest.main(verbosity=2)

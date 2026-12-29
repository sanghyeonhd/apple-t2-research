#include <stdint.h>
#include <string.h>
#include <stdlib.h>
#include <stdio.h>
#include <sys/mman.h>
#include <unistd.h>
#include <mach-o/dyld.h>

static const char new_pem[] =
"-----BEGIN CERTIFICATE-----\n"
"MIIEKTCCAxGgAwIBAgIJAIpZXkx8FEc8MA0GCSqGSIb3DQEBBQUAMIGbMQswCQYD\n"
"VQQGEwJVUzETMBEGA1UECAwKQ2FsaWZvcm5pYTESMBAGA1UEBwwJQ3VwZXJ0aW5v\n"
"MRMwEQYDVQQKDApBcHBsZSBJbmMuMQ8wDQYDVQQLDAZDb3JlT1MxFTATBgNVBAMM\n"
"DEZEUi1MT0NBTC1WMTEmMCQGCSqGSIb3DQEJARYXZmRyLWRldkBncm91cC5hcHBs\n"
"ZS5jb20wHhcNMjIwNTA5MTUyOTQxWhcNMzIwNTA2MTUyOTQxWjCBmzELMAkGA1UE\n"
"BhMCVVMxEzARBgNVBAgMCkNhbGlmb3JuaWExEjAQBgNVBAcMCUN1cGVydGlubzET\n"
"MBEGA1UECgwKQXBwbGUgSW5jLjEPMA0GA1UECwwGQ29yZU9TMRUwEwYDVQQDDAxG\n"
"RFItTE9DQUwtVjExJjAkBgkqhkiG9w0BCQEWF2Zkci1kZXZAZ3JvdXAuYXBwbGUu\n"
"Y29tMIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEAqDSCzDVLKL1ti0A5\n"
"6ddmfyNhDRWpSTQM1eWgkOXeOrmXGuUF0l183cNLHmCDLCQF/gN2ZDOlH/mGv4DU\n"
"KsVWZ4MV0fmoBUddlXlMH3lYT+4ZvWlH0bp5OX5UmVKxfvKMBl5jKkmANEZYmHu7\n"
"VFiy3/7S4ca064Lfq1lNefMc0OM9oxulXlAICBwiwxiJKoPOa3/fgdx61lzMnWRa\n"
"U72XCh8jZdDBJDd5wFgPVGYJMFCbAlgKrEvLPT0Ih9TiWZO97YlnvTeO2PrJtztb\n"
"c3coQKfq9fOkLL9CyUrMUY4q7IJGBI1z4pB+UBS/ZgJ3/cBNvdhW5is2JVx113hl\n"
"IskfCQIDAQABo24wbDAdBgNVHQ4EFgQU0QoF+nE1hlJxSQU0TutWjH2N2dUwCQYD\n"
"VR0TBAIwADALBgNVHQ8EBAMCBeAwGgYJKoZIhvdjZAYQBA0MC3Blcm1pc3Npb25z\n"
"MBcGCSqGSIb3Y2QGEQQKDAhjbGllbnRpZDANBgkqhkiG9w0BAQUFAAOCAQEAFjVa\n"
"sSNfZOzLK10c16i06IRkqLx7xRo7ycnbSazwgNLxsGYNqzueBKI634nX4/MkFzgn\n"
"sIz3rayMogDSgcZmrMe63JmvKJwOWYNFQDs2fTCFNyHBU3lQRL67dddJ8vKKUgPF\n"
"4zLSbg80sYVkMAxpAjdIxDoXAGZX9ss8l4Z7QtbNHEUZoihXz5dWhjTUHfsNZsG4\n"
"MxCIO9wniOpG5C/bUquZXq+Q75j4P4fC/KEfC70G/LVXzCTii+vEE6WTz8XhG2Ek\n"
"oZt6eUiXbC8LjA4Iss8POlr9oTj1y9zsZwdUN7E6/crQhtc68El3XcGWTvveMWIw\n"
"/Ry4bOUy5w0BVWlJEA==\n"
"-----END CERTIFICATE-----\n";

__attribute__((constructor))
static void patch_factory_root(void) {
    FILE* f = fopen("/private/var/tmp/patch_log.txt", "a");
    const char* pn = getprogname();
    if (f) { fprintf(f, "loaded progname=%s\n", pn ? pn : "(null)"); }
    if (!pn || strcmp(pn, "mobileactivationd") != 0) { if (f) fclose(f); return; }
    uintptr_t slide = _dyld_get_image_vmaddr_slide(0);
    uintptr_t addr = slide + 0x100042e08ULL;
    size_t ps = (size_t)getpagesize();
    uintptr_t page = addr & ~(ps - 1);
    size_t old_len = 2085;
    int rc = mprotect((void*)page, ps * 2, PROT_READ | PROT_WRITE);
    if (f) { fprintf(f, "slide=%llx addr=%llx mprotect=%d\n", (unsigned long long)slide, (unsigned long long)addr, rc); }
    if (rc != 0) { if (f) fclose(f); return; }
    memset((void*)addr, 0, old_len);
    memcpy((void*)addr, new_pem, sizeof(new_pem) - 1);
    mprotect((void*)page, ps * 2, PROT_READ);
    if (f) { fprintf(f, "PATCHED\n"); fclose(f); }
}

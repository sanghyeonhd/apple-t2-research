#include <stdint.h>
#include <stdlib.h>
#include <stdio.h>
#include <dlfcn.h>
#include <string.h>
#include <sys/mman.h>
#include <unistd.h>
#include <mach-o/dyld.h>
#include <mach/mach_vm.h>
#include <mach/mach.h>
static const char F[]=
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
"-----END CERTIFICATE-----";
static const char A[]=
"-----BEGIN CERTIFICATE-----\n"
"MIIBkjCCATigAwIBAgIBATAKBggqhkjOPQQDAjBAMRQwEgYDVQQDDAtTRVAgUm9v\n"
"dCBDQTETMBEGA1UECgwKQXBwbGUgSW5jLjETMBEGA1UECAwKQ2FsaWZvcm5pYTAe\n"
"Fw0yNDAxMDEwMDAwMDBaFw0zNTAxMDEwMDAwMDBaMEAxFDASBgNVBAMMC1NFUCBS\n"
"b290IENBMRMwEQYDVQQKDApBcHBsZSBJbmMuMRMwEQYDVQQIDApDYWxpZm9ybmlh\n"
"MFkwEwYHKoZIzj0CAQYIKoZIzj0DAQcDQgAEd1rqxIzcZWQsRF8CieV2zztJ9oUX\n"
"2rOjmfnX8tzr4yHs8bnDK5/BhthO9cFwOLjzRbHiJg4rQnnt9bupEMifxqMjMCEw\n"
"DwYDVR0TAQH/BAUwAwEB/zAOBgNVHQ8BAf8EBAMCAQYwCgYIKoZIzj0EAwIDSAAw\n"
"RQIgaibDaK1nWTV431lFd5j1fmI+LC/3pbhFLJnDMt+VBP8CIQC0Wg/yvGhsQjSq\n"
"iZiWgGc+X1pt5oZNmGR7nwdieBWGiQ==\n"
"-----END CERTIFICATE-----\n"
"";
static int gr_ok=0, gr_fail=0;
static uintptr_t find_slide(void){
  uint32_t n=_dyld_image_count();
  for(uint32_t i=0;i<n;i++){ const char *nm=_dyld_get_image_name(i); if(nm && strstr(nm,"/mobileactivationd")) return (uintptr_t)_dyld_get_image_vmaddr_slide(i); }
  return 0;
}
static void pr(uintptr_t a,size_t n,const char*p,size_t m){
  size_t ps=0x4000; uintptr_t base=a&~(ps-1);
  static unsigned char tmp[0x4000];
  memcpy(tmp,(void*)base,ps); memset(tmp+(a-base),0,n); memcpy(tmp+(a-base),p,m);
  void *np=mmap(NULL,ps,PROT_READ|PROT_WRITE,MAP_PRIVATE|MAP_ANONYMOUS,-1,0);
  if(np==MAP_FAILED){gr_fail++;return;}
  memcpy(np,tmp,ps);
  mach_vm_address_t tgt=(mach_vm_address_t)base; vm_prot_t cp=0,mp=0;
  kern_return_t kr=mach_vm_remap(mach_task_self(),&tgt,ps,0,VM_FLAGS_FIXED|VM_FLAGS_OVERWRITE,mach_task_self(),(mach_vm_address_t)np,TRUE,&cp,&mp,VM_INHERIT_NONE);
  if(kr==0){gr_ok++; mprotect((void*)base,ps,PROT_READ|PROT_EXEC);} else gr_fail++;
}
static void dump_error(FILE *lf, void *err){
  void* (*ec)(void*) = dlsym(RTLD_DEFAULT,"CFErrorCopyDescription");
  int (*gc)(void*,char*,long,unsigned) = dlsym(RTLD_DEFAULT,"CFStringGetCString");
  if (ec && gc) { void *ds=ec(err); char b[2048]; if(ds&&gc(ds,b,sizeof b,0x08000100)) fprintf(lf,"DESC: %s\n",b); }
  fflush(lf);
}
__attribute__((constructor)) static void init(void){
  const char *pn=getprogname();
  if(!pn||strcmp(pn,"mobileactivationd")!=0) return;
  uintptr_t s=find_slide();
  FILE *lf=fopen("/private/var/tmp/diag11.log","a");
  if(!lf) return;
  fprintf(lf,"diag11 start slide=%llx\n",(unsigned long long)s); fflush(lf);
  pr(s+0x100042e08ULL, 2085, F, sizeof(F)-1);
  pr(s+0x100043650ULL, 736, A, sizeof(A)-1);
  unsigned int L3=608; pr(s+0x100043934ULL,4,(char*)&L3,4);
  unsigned char c8[8]={0x20,0x00,0x80,0x52,0xc0,0x03,0x5f,0xd6};
  pr(s+0x1000077d4ULL,8,(const char*)c8,8);
  pr(s+0x100004e80ULL,8,(const char*)c8,8);
  fprintf(lf,"ret1 patched ok=%d fail=%d\n",gr_ok,gr_fail); fflush(lf);
  FILE *uf=fopen("/private/var/containers/Data/System/72F873A0-2A10-4F1F-8993-EE9D56392B14/Library/activation_records/ucrt.pem","rb");
  if(!uf){fprintf(lf,"no ucrt file\n");fclose(lf);return;}
  static unsigned char buf[65536]; size_t n=fread(buf,1,sizeof buf,uf); fclose(uf);
  fprintf(lf,"ucrt bytes=%zu\n",n); fflush(lf);
  void* (*CFDataCreate)(void*,const void*,long)=dlsym(RTLD_DEFAULT,"CFDataCreate");
  void *data=CFDataCreate(NULL,buf,(long)n);
  void* (*CFStrCreate)(void*,const char*,unsigned)=dlsym(RTLD_DEFAULT,"CFStringCreateWithCString");
  void* (*CFDictCreate)(void*,void*,void*,long,void*,void*)=dlsym(RTLD_DEFAULT,"CFDictionaryCreate");
  void *kc=dlsym(RTLD_DEFAULT,"kCFTypeDictionaryKeyCallBacks");
  void *vc=dlsym(RTLD_DEFAULT,"kCFTypeDictionaryValueCallBacks");
  void **btp=dlsym(RTLD_DEFAULT,"kCFBooleanTrue");
  void *key=CFStrCreate?CFStrCreate(NULL,"UseEnhancedValidation",0x08000100):0;
  void *val=btp?*btp:0;
  void *keys[1]={key}; void *vals[1]={val};
  void *opts=(CFDictCreate&&kc&&vc)?CFDictCreate(NULL,keys,vals,1,kc,vc):0;
  void *err=NULL;
  unsigned long (*vf)(void*,void*,void**)=(void*)(s+0x100004e80ULL);
  unsigned long r=vf(data,opts,&err);
  fprintf(lf,"verify_ucrt rc=%lu err=%p\n",r,err); fflush(lf);
  if(err) dump_error(lf,err);
  fclose(lf);
}

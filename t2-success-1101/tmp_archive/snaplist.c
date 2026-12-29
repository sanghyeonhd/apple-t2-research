#include <stdio.h>
#include <fcntl.h>
#include <unistd.h>
#include <stdlib.h>
#include <string.h>
#include <errno.h>
#include <sys/attr.h>
#include <sys/snapshot.h>
typedef struct { uint32_t length; attribute_set_t returned; attrreference_t name_info; } val_attrs_t;
int main(int argc,char**argv){
  const char*vol=argc>1?argv[1]:"/";
  int fd=open(vol,O_RDONLY,0);
  if(fd<0){printf("open fail errno=%d\n",errno);return 1;}
  struct attrlist al; memset(&al,0,sizeof al);
  al.commonattr=ATTR_BULK_REQUIRED;
  char buf[2048]; int rc=0; int total=0;
  while((rc=fs_snapshot_list(fd,&al,buf,sizeof buf,0))>0){
    char *p=buf;
    for(int i=0;i<rc;i++){
      val_attrs_t*e=(val_attrs_t*)p;
      if(e->returned.commonattr & ATTR_CMN_NAME) printf("SNAP %s\n", (char*)(&e->name_info)+e->name_info.attr_dataoffset);
      if(e->length==0) break;
      p+=e->length;
    }
    total+=rc;
    if(total>1000) break;
  }
  printf("rc=%d errno=%d total=%d\n",rc,errno,total);
  close(fd);
  return 0;
}

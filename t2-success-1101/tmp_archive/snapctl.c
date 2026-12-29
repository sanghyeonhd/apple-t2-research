#include <stdio.h>
#include <fcntl.h>
#include <unistd.h>
#include <stdlib.h>
#include <string.h>
#include <errno.h>
#include <sys/attr.h>
#include <sys/snapshot.h>
typedef struct { uint32_t length; attribute_set_t returned; attrreference_t name_info; } val_attrs_t;
static void list(int fd){
  struct attrlist al; memset(&al,0,sizeof al); al.commonattr=ATTR_BULK_REQUIRED;
  char buf[2048]; int rc=0;
  while((rc=fs_snapshot_list(fd,&al,buf,sizeof buf,0))>0){
    char *p=buf;
    for(int i=0;i<rc;i++){ val_attrs_t*e=(val_attrs_t*)p;
      if(e->returned.commonattr & ATTR_CMN_NAME) printf("SNAP %s\n",(char*)(&e->name_info)+e->name_info.attr_dataoffset);
      if(e->length==0)break; p+=e->length; }
  }
}
int main(int argc,char**argv){
  if(argc<2){return 1;}
  const char*vol=argc>4?argv[4]:"/";
  int fd=open(vol,O_RDONLY,0); if(fd<0){printf("open fail %d\n",errno);return 1;}
  int r=0;
  if(!strcmp(argv[1],"list")) list(fd);
  else if(!strcmp(argv[1],"create")){errno=0; r=fs_snapshot_create(fd,argv[2],0); printf("create rc=%d errno=%d\n",r,errno);}
  else if(!strcmp(argv[1],"delete")){errno=0; r=fs_snapshot_delete(fd,argv[2],0); printf("delete rc=%d errno=%d\n",r,errno);}
  else if(!strcmp(argv[1],"rename")){errno=0; r=fs_snapshot_rename(fd,argv[2],argv[3],0); printf("rename rc=%d errno=%d\n",r,errno);}
  else if(!strcmp(argv[1],"revert")){errno=0; r=fs_snapshot_revert(fd,argv[2],0); printf("revert rc=%d errno=%d\n",r,errno);}
  close(fd); return 0;
}

#include <stdio.h>
#include <dlfcn.h>
int main(int argc, char **argv) {
    const char *p = "/Volumes/UTM/UTM.app/Contents/Frameworks/qemu-x86_64-softmmu.framework/Versions/Current/qemu-x86_64-softmmu";
    void *h = dlopen(p, RTLD_NOW | RTLD_GLOBAL);
    if (!h) { fprintf(stderr, "dlopen: %s\n", dlerror()); return 1; }
    void (*qemu_init)(int, char **) = dlsym(h, "qemu_init");
    int (*qemu_main_loop)(void) = dlsym(h, "qemu_main_loop");
    void (*qemu_cleanup)(void) = dlsym(h, "qemu_cleanup");
    if (!qemu_init || !qemu_main_loop) { fprintf(stderr, "dlsym failed\n"); return 1; }
    qemu_init(argc, argv);
    qemu_main_loop();
    qemu_cleanup();
    return 0;
}

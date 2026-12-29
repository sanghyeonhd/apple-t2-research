#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>

extern int aks_system_key_get_public(uint32_t a, uint32_t b, void **out_data);
extern const uint8_t* CFDataGetBytePtr(void* d);
extern long CFDataGetLength(void* d);

int main(int argc, char** argv) {
    uint32_t kc = (argc > 1) ? (uint32_t)strtoul(argv[1], 0, 0) : 1;
    uint32_t ki = (argc > 2) ? (uint32_t)strtoul(argv[2], 0, 0) : 1;
    void* data = NULL;
    printf("calling aks_system_key_get_public(%u, %u)\n", kc, ki); fflush(stdout);
    int rc = aks_system_key_get_public(kc, ki, &data);
    printf("rc=%d (0x%x) data=%p\n", rc, rc, data); fflush(stdout);
    if (rc != 0 || !data) { printf("ERROR rc=0x%x\n", rc); return 1; }
    const uint8_t* p = CFDataGetBytePtr(data);
    long n = CFDataGetLength(data);
    printf("SIK pub (%ld bytes): ", n);
    for (long i = 0; i < n; i++) printf("%02x", p[i]);
    printf("\n");
    return 0;
}

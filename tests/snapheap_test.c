
#include <assert.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "port/snapheap.h"
void portCheckHostAddress(const void* p, const char* what) { (void)what; assert((uintptr_t)p >= 0x80000000u); }
int main(void) {
  void* base; size_t used;
  char* a=portSnapMalloc(24*1024*1024); assert(a); memset(a,0x5a,24*1024*1024);
  char* b=portSnapCalloc(16,1024*1024); assert(b && b[16*1024*1024-1]==0);
  portSnapHeapExtent(&base,&used); assert(used>=40*1024*1024);
  char* snapshot=malloc(used); assert(snapshot); memcpy(snapshot,base,used);
  portSnapFree(a); portSnapFree(b);
  char* c=portSnapMalloc(72*1024*1024); assert(c); memset(c,0xff,72*1024*1024); portSnapFree(c);
  assert(portSnapHeapCommit(used)); memcpy(base,snapshot,used); portSnapHeapRestored();
  assert((unsigned char)a[0]==0x5a && (unsigned char)a[24*1024*1024-1]==0x5a && b[0]==0);
  a=portSnapRealloc(a,32*1024*1024); assert(a && (unsigned char)a[0]==0x5a); portSnapFree(a); portSnapFree(b); free(snapshot);
  assert(!portSnapHeapCommit((size_t)2<<30));
  puts("heap allocation, realloc, commit bounds and snapshot restore passed");
}

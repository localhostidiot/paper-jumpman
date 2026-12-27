#include <cstdint>
#include <cmath>
#include <cassert>
#include <cstdio>
using s8=int8_t;
void ClampStick(s8* px, s8* py, const s8 max, const s8 xy, const s8 min) {
  int32_t x = *px; // NOLINT(*-str34-c)
  int32_t y = *py; // NOLINT(*-str34-c)

  int32_t signX = 0;
  if (0 <= x) {
    signX = 1;
  } else {
    signX = -1;
    x = -x;
  }

  int8_t signY = 0;
  if (0 <= y) {
    signY = 1;
  } else {
    signY = -1;
    y = -y;
  }

  if (x <= min) {
    x = 0;
  } else {
    x -= min;
  }
  if (y <= min) {
    y = 0;
  } else {
    y -= min;
  }

  if (x == 0 && y == 0) {
    *px = *py = 0;
    return;
  }

  x = x * max / (INT8_MAX - min);
  y = y * max / (INT8_MAX - min);

  if (xy * y <= xy * x) {
    if (const int32_t d = xy * x + (max - xy) * y; xy * max < d) {
      x = xy * max * x / d;
      y = xy * max * y / d;
    }
  } else {
    if (const int32_t d = xy * y + (max - xy) * x; xy * max < d) {
      x = xy * max * x / d;
      y = xy * max * y / d;
    }
  }

  *px = static_cast<s8>(signX * x);
  *py = static_cast<s8>(signY * y);
}


int main(){
for(int axis=0;axis<2;++axis) for(int sign=-1;sign<=1;sign+=2){
    s8 x=axis==0?sign*80:0,y=axis==1?sign*80:0;
    ClampStick(&x,&y,72,40,15); assert(abs(axis==0?x:y)==41);
    x=axis==0?sign*127:0;y=axis==1?sign*127:0;
    ClampStick(&x,&y,72,40,15); assert((axis==0?x:y)==sign*72);
    assert(abs(axis==0?x:y)>48);printf("axis=%d sign=%d postclamp=%d,%d PASS\n",axis,sign,x,y);
}
}

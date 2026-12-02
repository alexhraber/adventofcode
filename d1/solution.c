#include <stdint.h>
#include <stdio.h>

static inline unsigned offer(uint64_t *s, unsigned w, uint64_t k) {
  if (k <= s[w]) return w;
  s[w] = k;
  w = s[0] < s[1] ? 0 : 1;
  return s[2] < s[w] ? 2 : w;
}

static unsigned product(uint64_t *s, unsigned m) {
  return ((s[0]^m)&1023) * ((s[1]^m)&1023) * ((s[2]^m)&1023);
}

int main(int argc, char **argv) {
  if (argc != 2) return 1;
  FILE *f = fopen(argv[1], "rb");
  if (!f) return 1;
  uint64_t count[1000] = {0}, top[3] = {0}, bot[3] = {0};
  unsigned char buf[65536];
  unsigned t = 0, b = 0;
  size_t len;

  while ((len = fread(buf, 1, sizeof buf, f))) {
    if (len % 4 == 1 || len % 4 == 2) return 1;
    for (size_t i = 0; i < len; i += 4) {
      unsigned x=buf[i]-48, y=buf[i+1]-48, z=buf[i+2]-48;
      if (x>9 || y>9 || z>9 || (i+3<len && buf[i+3]!='\n')) return 1;
      count[100*x + 10*y + z]++;
    }
  }

  if (ferror(f)) return 1;
  fclose(f);

  for (unsigned n = 0; n < 1000; n++) if (count[n]) {
    uint64_t k = (count[n] << 10) | n;
    t = offer(top, t, k);
    b = offer(bot, b, ~k);
  }

  if (!top[t]) return 1;
  printf("%u\n%u\n", product(top, 0), product(bot, 1023));
}

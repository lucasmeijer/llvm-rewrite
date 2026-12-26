// zlib for instrprof.goose's name blob (collectGlobalObjectNameStrings in llvm/lib/ProfileData/InstrProf.cpp:
// compression::zlib::compress at BestSizeCompression). LLVM's opt links the system libz.so.1; the same library is
// loaded here at run time (dlopen, so no zlib headers or link-time library are needed), so the compressed bytes are
// identical. Slices cross as { data, len } (goose's sl_u8).
#include <dlfcn.h>
#include <stdint.h>

typedef struct { uint8_t *data; int64_t len; } gz_sl;
typedef int (*gz_compress2_t)(unsigned char *, unsigned long *, const unsigned char *, unsigned long, int);
typedef unsigned long (*gz_bound_t)(unsigned long);

static gz_compress2_t gz_compress2;
static gz_bound_t gz_bound;

static int gz_load(void) {
    if (gz_compress2) return 1;
    void *h = dlopen("libz.so.1", RTLD_NOW | RTLD_LOCAL);
    if (!h) return 0;
    gz_compress2 = (gz_compress2_t)dlsym(h, "compress2");
    gz_bound = (gz_bound_t)dlsym(h, "compressBound");
    return gz_compress2 && gz_bound;
}

// compressBound(n), or -1 when libz.so.1 cannot be loaded
int64_t goose_zlib_bound(int64_t n) {
    if (!gz_load()) return -1;
    return (int64_t)gz_bound((unsigned long)n);
}

// compress2(dst, &len, src, n, level): the compressed length, or -1 (no zlib) / -2 - zlib's error code
int64_t goose_zlib_compress(gz_sl src, gz_sl dst, int32_t level) {
    if (!gz_load()) return -1;
    unsigned long len = (unsigned long)dst.len;
    int r = gz_compress2(dst.data, &len, src.data, (unsigned long)src.len, level);
    if (r != 0) return -2 - (r < 0 ? -r : r);
    return (int64_t)len;
}

// uncompress(dst, &len, src, n) (zlib::decompress, for sample_prof_binary.goose's compressed sections): the
// decompressed length, or -1 (no zlib) / -2 - zlib's error code
typedef int (*gz_uncompress_t)(unsigned char *, unsigned long *, const unsigned char *, unsigned long);
static gz_uncompress_t gz_uncompress;
int64_t goose_zlib_uncompress(gz_sl src, gz_sl dst) {
    if (!gz_uncompress) {
        void *h = dlopen("libz.so.1", RTLD_NOW | RTLD_LOCAL);
        if (!h) return -1;
        gz_uncompress = (gz_uncompress_t)dlsym(h, "uncompress");
        if (!gz_uncompress) return -1;
    }
    unsigned long len = (unsigned long)dst.len;
    int r = gz_uncompress(dst.data, &len, src.data, (unsigned long)src.len);
    if (r != 0) return -2 - (r < 0 ? -r : r);
    return (int64_t)len;
}

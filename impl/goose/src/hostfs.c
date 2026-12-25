// The real file system for gcov.goose (GCOVProfiling's vfs::getRealFileSystem): sys::fs::status-based existence,
// sys::fs::current_path (llvm/lib/Support/Unix/Path.inc: $PWD when it is absolute and names the same directory as
// ".", else getcwd) and raw_fd_ostream(Name, EC, OF_None) (open(O_WRONLY | O_CREAT | O_TRUNC | O_CLOEXEC, 0666),
// the error text being std::error_code::message(), i.e. strerror). Slices cross as { data, len } (goose's sl_u8).
#include <errno.h>
#include <fcntl.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>
#include <unistd.h>

typedef struct { uint8_t *data; int64_t len; } gfs_sl;

static char *gfs_cstr(gfs_sl s) {
    char *p = (char *)malloc((size_t)s.len + 1);
    if (!p) return 0;
    memcpy(p, s.data, (size_t)s.len);
    p[s.len] = 0;
    return p;
}

// sys::fs::exists (status succeeds; a directory counts)
int64_t goose_fs_exists(gfs_sl path) {
    if (path.len == 0) return 0;
    char *p = gfs_cstr(path);
    if (!p) return 0;
    struct stat st;
    int r = stat(p, &st);
    free(p);
    return r == 0 ? 1 : 0;
}

// sys::fs::current_path into out: the length, or -1 (an error or a path longer than out)
int64_t goose_fs_current_path(gfs_sl out) {
    const char *pwd = getenv("PWD");
    struct stat a, b;
    if (pwd && pwd[0] == '/' && stat(pwd, &a) == 0 && stat(".", &b) == 0 && a.st_dev == b.st_dev &&
        a.st_ino == b.st_ino) {
        size_t n = strlen(pwd);
        if ((int64_t)n > out.len) return -1;
        memcpy(out.data, pwd, n);
        return (int64_t)n;
    }
    size_t cap = 4096;
    for (;;) {
        char *buf = (char *)malloc(cap);
        if (!buf) return -1;
        if (getcwd(buf, cap)) {
            size_t n = strlen(buf);
            int64_t r = -1;
            if ((int64_t)n <= out.len) { memcpy(out.data, buf, n); r = (int64_t)n; }
            free(buf);
            return r;
        }
        int e = errno;
        free(buf);
        if (e != ENOMEM && e != ERANGE) return -1;
        cap *= 2;
    }
}

// raw_fd_ostream(path) + write + close: 0, or the length of the error message copied into err (open failures);
// -1 when writing or closing fails (raw_fd_ostream's fatal "IO failure on output stream")
int64_t goose_fs_write_file_errno(gfs_sl path, gfs_sl data, gfs_sl err) {
    char *p = gfs_cstr(path);
    if (!p) return -1;
    int fd = open(p, O_WRONLY | O_CREAT | O_TRUNC | O_CLOEXEC, 0666);
    free(p);
    if (fd < 0) {
        const char *m = strerror(errno);
        size_t n = strlen(m);
        if ((int64_t)n > err.len) n = (size_t)err.len;
        memcpy(err.data, m, n);
        return n == 0 ? -1 : (int64_t)n;
    }
    int64_t off = 0;
    while (off < data.len) {
        ssize_t w = write(fd, data.data + off, (size_t)(data.len - off));
        if (w < 0) {
            if (errno == EINTR) continue;
            close(fd);
            return -1;
        }
        off += w;
    }
    if (close(fd) != 0) return -1;
    return 0;
}

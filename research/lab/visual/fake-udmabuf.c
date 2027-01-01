/* fake-udmabuf.c - LD_PRELOAD shim that lets kwin_wayland --virtual (Plasma 6.8+) composite with llvmpipe
 * on a kernel that has neither DRM nor /dev/udmabuf. TEST RIG ONLY.
 *
 * KWin opens /dev/udmabuf; if that works it creates a software render device and allocates its buffers as
 * memfds converted to dma-bufs. Mesa's llvmpipe imports such a descriptor with a plain mmap(), which works on the memfd
 * itself. So: opening /dev/udmabuf returns /dev/null (a real character device, fstat works), UDMABUF_CREATE returns a
 * duplicate of the memfd, and DMA_BUF_IOCTL_SYNC succeeds without doing anything.
 *
 *   gcc -shared -fPIC -O2 -o fake-udmabuf.so fake-udmabuf.c -ldl
 *   LD_PRELOAD=/path/fake-udmabuf.so kwin_wayland --virtual ...
 * FAKE_UDMABUF_DEBUG=1 logs every intercepted call to stderr.
 */
#define _GNU_SOURCE
#include <dlfcn.h>
#include <errno.h>
#include <fcntl.h>
#include <linux/dma-buf.h>
#include <linux/udmabuf.h>
#include <stdarg.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/ioctl.h>
#include <sys/stat.h>
#include <sys/types.h>
#include <unistd.h>

#define DEV "/dev/udmabuf"
#define LOG(...) do { if (getenv("FAKE_UDMABUF_DEBUG")) fprintf(stderr, "fake-udmabuf: " __VA_ARGS__); } while (0)

static int is_dev(const char *p) { return p && strcmp(p, DEV) == 0; }
static int fake_open(void)
{
    static int (*real)(const char *, int, ...);
    if (!real) real = dlsym(RTLD_NEXT, "open");
    int fd = real("/dev/null", O_RDWR | O_CLOEXEC);
    LOG("open -> %d\n", fd);
    return fd;
}

#define OPEN_BODY(NAME)                                                                       \
    int NAME(const char *path, int flags, ...)                                                \
    {                                                                                         \
        static int (*real)(const char *, int, ...);                                           \
        if (is_dev(path)) return fake_open();                                                 \
        if (!real) real = dlsym(RTLD_NEXT, #NAME);                                            \
        mode_t mode = 0;                                                                      \
        if (flags & (O_CREAT | __O_TMPFILE)) { va_list a; va_start(a, flags); mode = va_arg(a, mode_t); va_end(a); } \
        return real(path, flags, mode);                                                       \
    }
OPEN_BODY(open)
OPEN_BODY(open64)
#define OPENAT_BODY(NAME)                                                                     \
    int NAME(int dir, const char *path, int flags, ...)                                       \
    {                                                                                         \
        static int (*real)(int, const char *, int, ...);                                      \
        if (is_dev(path)) return fake_open();                                                 \
        if (!real) real = dlsym(RTLD_NEXT, #NAME);                                            \
        mode_t mode = 0;                                                                      \
        if (flags & (O_CREAT | __O_TMPFILE)) { va_list a; va_start(a, flags); mode = va_arg(a, mode_t); va_end(a); } \
        return real(dir, path, flags, mode);                                                  \
    }
OPENAT_BODY(openat)
OPENAT_BODY(openat64)
/* _FORTIFY_SOURCE variants */
int __open_2(const char *p, int f) { return open(p, f); }
int __open64_2(const char *p, int f) { return open64(p, f); }

int ioctl(int fd, unsigned long req, ...)
{
    static int (*real)(int, unsigned long, ...);
    va_list a; va_start(a, req); void *arg = va_arg(a, void *); va_end(a);
    if (!real) real = dlsym(RTLD_NEXT, "ioctl");
    if (req == UDMABUF_CREATE) {
        struct udmabuf_create *c = arg;
        int r = fcntl(c->memfd, F_DUPFD_CLOEXEC, 3);
        LOG("UDMABUF_CREATE memfd %u offset %llu size %llu -> %d\n", c->memfd,
            (unsigned long long)c->offset, (unsigned long long)c->size, r);
        return r;
    }
    if (req == UDMABUF_CREATE_LIST) {
        struct udmabuf_create_list *l = arg;
        if (l->count != 1) { LOG("UDMABUF_CREATE_LIST count %u unsupported\n", l->count); errno = EINVAL; return -1; }
        int r = fcntl(l->list[0].memfd, F_DUPFD_CLOEXEC, 3);
        LOG("UDMABUF_CREATE_LIST -> %d\n", r);
        return r;
    }
    if (req == DMA_BUF_IOCTL_SYNC) return 0;
    return real(fd, req, arg);
}

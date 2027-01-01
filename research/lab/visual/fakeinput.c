/* fakeinput.c - tiny client for KWin's org_kde_kwin_fake_input protocol (needs KWIN_WAYLAND_NO_PERMISSION_CHECKS=1).
 * usage: fakeinput CMD [ARGS] [CMD [ARGS]]...       coordinates are LOGICAL pixels (screenshot pixels / scale)
 *   move X Y | click | rclick | mclick | down | up | sleep MS | scroll DY | key NAMEorCODE | combo CODE+CODE | drag X1 Y1 X2 Y2
 * key codes are linux/input-event-codes.h numbers; names: esc enter tab space up down left right meta
 */
#include <linux/input-event-codes.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <wayland-client.h>
#include "fake-input-client-protocol.h"
static struct org_kde_kwin_fake_input *fi; static struct wl_display *d;
static void g(void *u, struct wl_registry *r, uint32_t n, const char *i, uint32_t v)
{ (void)u; if (!strcmp(i, org_kde_kwin_fake_input_interface.name)) fi = wl_registry_bind(r, n, &org_kde_kwin_fake_input_interface, v < 4 ? v : 4); }
static void gr(void *u, struct wl_registry *r, uint32_t n) { (void)u; (void)r; (void)n; }
static const struct wl_registry_listener L = { g, gr };
static void sync_ms(int ms) { wl_display_roundtrip(d); usleep(ms * 1000); }
static void mv(double x, double y) { org_kde_kwin_fake_input_pointer_motion_absolute(fi, wl_fixed_from_double(x), wl_fixed_from_double(y)); sync_ms(60); }
static void btn(int b, int s) { org_kde_kwin_fake_input_button(fi, b, s); sync_ms(60); }
static int code(const char *s)
{
    static const struct { const char *n; int c; } t[] = {{"esc",KEY_ESC},{"enter",KEY_ENTER},{"tab",KEY_TAB},{"space",KEY_SPACE},{"up",KEY_UP},{"down",KEY_DOWN},{"left",KEY_LEFT},{"right",KEY_RIGHT},{"meta",KEY_LEFTMETA}};
    for (unsigned i = 0; i < sizeof t / sizeof *t; i++) if (!strcmp(s, t[i].n)) return t[i].c;
    return atoi(s);
}
int main(int c, char **v)
{
    if (!(d = wl_display_connect(NULL))) { fprintf(stderr, "no display\n"); return 1; }
    struct wl_registry *r = wl_display_get_registry(d); wl_registry_add_listener(r, &L, NULL); wl_display_roundtrip(d);
    if (!fi) { fprintf(stderr, "fake input protocol not offered\n"); return 1; }
    org_kde_kwin_fake_input_authenticate(fi, "rig", "test rig"); sync_ms(100);
#define A(n) (i + (n) < c ? v[i + (n)] : "0")
    for (int i = 1; i < c; i++) {
        const char *k = v[i];
        if (!strcmp(k, "move")) { mv(atof(A(1)), atof(A(2))); i += 2; }
        else if (!strcmp(k, "click")) { btn(BTN_LEFT, 1); btn(BTN_LEFT, 0); }
        else if (!strcmp(k, "rclick")) { btn(BTN_RIGHT, 1); btn(BTN_RIGHT, 0); }
        else if (!strcmp(k, "mclick")) { btn(BTN_MIDDLE, 1); btn(BTN_MIDDLE, 0); }
        else if (!strcmp(k, "down")) btn(BTN_LEFT, 1);
        else if (!strcmp(k, "up")) btn(BTN_LEFT, 0);
        else if (!strcmp(k, "sleep")) { sync_ms(atoi(A(1))); i++; }
        else if (!strcmp(k, "scroll")) { org_kde_kwin_fake_input_axis(fi, 0, wl_fixed_from_double(atof(A(1)))); sync_ms(60); i++; }
        else if (!strcmp(k, "key")) { int q = code(A(1)); org_kde_kwin_fake_input_keyboard_key(fi, q, 1); sync_ms(40); org_kde_kwin_fake_input_keyboard_key(fi, q, 0); sync_ms(40); i++; }
        else if (!strcmp(k, "combo")) { char b[64]; snprintf(b, 64, "%s", A(1)); char *p = strchr(b, '+'); if (p) *p++ = 0; int q = code(b), w = p ? code(p) : 0;
            org_kde_kwin_fake_input_keyboard_key(fi, q, 1); if (w) { org_kde_kwin_fake_input_keyboard_key(fi, w, 1); sync_ms(40); org_kde_kwin_fake_input_keyboard_key(fi, w, 0); } org_kde_kwin_fake_input_keyboard_key(fi, q, 0); sync_ms(40); i++; }
        else if (!strcmp(k, "drag")) { double x1 = atof(A(1)), y1 = atof(A(2)), x2 = atof(A(3)), y2 = atof(A(4)); mv(x1, y1); btn(BTN_LEFT, 1);
            for (int s = 1; s <= 10; s++) mv(x1 + (x2 - x1) * s / 10, y1 + (y2 - y1) * s / 10);
            btn(BTN_LEFT, 0); i += 4; }
        else { fprintf(stderr, "unknown: %s\n", k); return 2; }
    }
    wl_display_roundtrip(d); wl_display_disconnect(d); return 0;
}

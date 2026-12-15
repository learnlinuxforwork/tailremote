// libFuzzer harness: HTTP request head parsing + header/cookie/query helpers.
#include "tailhttp_request_internal.h"
#include <sys/socket.h>
int LLVMFuzzerTestOneInput(const uint8_t *data, size_t size) {
    int sv[2];
    if (size > 65536 || socketpair(AF_UNIX, SOCK_STREAM, 0, sv) != 0) return 0;
    if (size) { ssize_t w = write(sv[1], data, size); (void)w; }
    close(sv[1]);
    tailhttp_conn_t conn; memset(&conn, 0, sizeof(conn));
    conn.fd = sv[0]; conn.rx_cap = 16384; conn.rx_buf = malloc(conn.rx_cap);
    snprintf(conn.peer_ip, sizeof(conn.peer_ip), "127.0.0.1");
    tailhttp_req_t req;
    if (tailhttp_parse_request_head(&conn, &req) == PARSE_OK) {
        char buf[256];
        (void)tailhttp_header(&req, "Host");
        (void)tailhttp_cookie(&req, "tr_auth", buf, sizeof(buf));
        (void)tailhttp_query_param(&req, "token", buf, sizeof(buf));
        (void)tailhttp_origin_matches(tailhttp_header(&req, "Origin"), "https://x.ts.net");
        tailhttp_free_req(&req);
    }
    free(conn.rx_buf); close(sv[0]);
    return 0;
}

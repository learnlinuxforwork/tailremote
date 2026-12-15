// libFuzzer harness: JSON parser used for every API request body.
#include "tr_json.h"
int LLVMFuzzerTestOneInput(const uint8_t *data, size_t size) {
    tr_jv_t *v = tr_json_parse((const char *)data, size);
    if (v) { (void)tr_jv_str(tr_jv_get(v, "token"), ""); (void)tr_jv_bool(tr_jv_get(v, "enabled"), 0); tr_json_free(v); }
    return 0;
}

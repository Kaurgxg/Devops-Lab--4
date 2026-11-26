#!/usr/bin/env bash
# Minimal encrypted secret store (AES-256-GCM). The key lives in .vault.key (gitignored).
#   ./vault_ctl.sh put NAME VALUE      store a secret (encrypted)
#   ./vault_ctl.sh inject -- CMD ...   run CMD with secrets in its environment (memory only)
set -e
export VAULT_KEY_FILE=${VAULT_KEY_FILE:-.vault.key}
export VAULT_STORE=${VAULT_STORE:-secrets.enc.json}
if [ ! -f "$VAULT_KEY_FILE" ]; then
  head -c 32 /dev/urandom | base64 > "$VAULT_KEY_FILE"; chmod 600 "$VAULT_KEY_FILE"
fi
python3 - "$@" <<'PY'
import sys, os, json, base64, subprocess
from cryptography.hazmat.primitives.ciphers.aead import AESGCM
key = base64.b64decode(open(os.environ["VAULT_KEY_FILE"]).read())
store_path = os.environ["VAULT_STORE"]
store = json.load(open(store_path)) if os.path.exists(store_path) else {}
a = AESGCM(key)
cmd = sys.argv[1]
if cmd == "put":
    name, value = sys.argv[2], sys.argv[3]
    nonce = os.urandom(12)
    store[name] = base64.b64encode(nonce + a.encrypt(nonce, value.encode(), name.encode())).decode()
    json.dump(store, open(store_path, "w"), indent=2)
    print(f"[ENCRYPTED] Stored AES-256-GCM ciphertext for {name} in {store_path} (plaintext never saved)")
elif cmd == "inject":
    env = dict(os.environ)
    for n, blob in store.items():
        raw = base64.b64decode(blob)
        env[n] = a.decrypt(raw[:12], raw[12:], n.encode()).decode()
    sys.exit(subprocess.call(sys.argv[3:], env=env))
else:
    sys.exit("usage: vault_ctl.sh put NAME VALUE | inject -- CMD")
PY

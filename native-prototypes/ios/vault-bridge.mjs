// Integration prototype. Not loaded by the production web app.
export function createNativeVaultAdapter({plugin, snapshot, derive, read, decode}) {
  const assertCurrent = expected => {
    const current = snapshot();
    if (document.hidden || !current || current.generation !== expected.generation ||
        current.account !== expected.account || current.raw !== expected.raw)
      throw new Error("Tresorzustand geändert");
  };
  const capture = () => {
    const state = snapshot();
    if (!state || document.hidden || !state.raw ||
        !/^(local|[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12})$/i.test(state.account))
      throw new Error("Kein gültiger Tresor");
    return state;
  };
  return Object.freeze({
    async enroll(password) {
      const state = capture(), record = JSON.parse(state.raw);
      const key = await derive(password, decode(record.salt));
      await read(key, record);
      assertCurrent(state);
      const bytes = new Uint8Array(await crypto.subtle.exportKey("raw", key));
      try {
        assertCurrent(state);
        await plugin.enroll({account:state.account,key:btoa(String.fromCharCode(...bytes))});
        assertCurrent(state);
      } finally { bytes.fill(0); }
    },
    async unlock() {
      const state = capture(), record = JSON.parse(state.raw);
      const result = await plugin.unlock({account:state.account});
      const bytes = decode(result.key);
      try {
        assertCurrent(state);
        if (bytes.length !== 32) throw new Error("Ungültiger Schlüssel");
        const key = await crypto.subtle.importKey("raw",bytes,"AES-GCM",false,["encrypt","decrypt"]);
        const data = await read(key,record);
        assertCurrent(state);
        return {key,data,salt:decode(record.salt),generation:state.generation};
      } finally { bytes.fill(0); }
    },
    async remove() {
      const state = capture();
      assertCurrent(state);
      await plugin.remove({account:state.account});
    }
  });
}

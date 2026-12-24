// The browser entry imports zlib even when compression commands are disabled.
export const constants = {};
export function gzipSync() { throw Error('Kompresi tidak tersedia.'); }
export const gunzipSync = gzipSync;

'use strict';

/* Git tasks return immediately from the native bridge and report progress by task ID. */
const GitService = (() => {
  const pause = ms => new Promise(resolve => setTimeout(resolve, ms));
  let support;
  function available() {
    if (!Projects.available()) return Promise.resolve(false);
    return support ||= Projects.request('gitAvailable').catch(() => false);
  }
  async function run(operation, id, payload = {}, progress = null, signal = null) {
    if (signal?.aborted) throw new Error('操作已取消。');
    const token = await Projects.request('gitStart', id, operation, JSON.stringify(payload));
    const cancel = () => Projects.request('gitCancel', token).catch(() => {});
    signal?.addEventListener('abort', cancel, {once:true});
    try {
      if (signal?.aborted) await cancel();
      while (true) {
        const result = await Projects.request('gitPoll', token);
        if (result.done) {
          if (result.error) throw new Error(result.error);
          return result.result;
        }
        progress?.(result);
        await pause(progress ? 160 : 80);
      }
    } finally {
      signal?.removeEventListener('abort', cancel);
    }
  }
  return {available, run};
})();

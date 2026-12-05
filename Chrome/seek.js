(() => {
  const offset = { F18: -5, F19: 5 };

  window.addEventListener("keydown", (event) => {
    if (!event.isTrusted || event.repeat || event.altKey || event.ctrlKey ||
        event.metaKey || event.shiftKey || !Object.hasOwn(offset, event.code)) return;
    if (document.visibilityState !== "visible") return;

    const player = document.querySelector("#movie_player");
    const video = player?.querySelector("video");
    if (!video || player.classList.contains("ad-showing") || !video.seekable.length) return;

    const start = video.seekable.start(0);
    const end = video.seekable.end(video.seekable.length - 1);
    const target = Math.max(start, Math.min(end, video.currentTime + offset[event.code]));
    if (!Number.isFinite(target)) return;

    event.preventDefault();
    event.stopImmediatePropagation();
    video.currentTime = target;
  }, true);
})();

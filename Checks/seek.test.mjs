import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { test } from "node:test";
import { runInNewContext } from "node:vm";

const source = readFileSync(new URL("../Chrome/seek.js", import.meta.url), "utf8");

function fixture() {
  const video = { currentTime: 20, seekable: { length: 1, start: () => 0, end: () => 30 } };
  const player = { querySelector: () => video, classList: { contains: () => false } };
  const document = { visibilityState: "visible", querySelector: () => player };
  let listener;
  runInNewContext(source, {
    document,
    window: { addEventListener(_type, callback) { listener = callback; } }
  });

  function press(code, options = {}) {
    let handled = false;
    listener({
      code, isTrusted: true, preventDefault() { handled = true; },
      stopImmediatePropagation() {}, ...options
    });
    return handled;
  }

  return { video, player, document, press };
}

test("Seek five seconds forward with F19", () => {
    const { press, video } = fixture();
    assert.equal(press("F19"), true);
    assert.equal(video.currentTime, 25);
});

test("Seek five seconds backward with F18", () => {
    const { press, video } = fixture();
    assert.equal(press("F18"), true);
    assert.equal(video.currentTime, 15);
});

test("Clamp forward seeking to the end of the video", () => {
    const { press, video } = fixture();
    video.currentTime = 29;
    assert.equal(press("F19"), true);
    assert.equal(video.currentTime, 30);
});

test("Clamp backward seeking to the start of the video", () => {
    const { press, video } = fixture();
    video.currentTime = 2;
    assert.equal(press("F18"), true);
    assert.equal(video.currentTime, 0);
});

test("Ignore JavaScript-dispatched keyboard events", () => {
    const { press, video } = fixture();
    assert.equal(press("F18", { isTrusted: false }), false);
    assert.equal(video.currentTime, 20);
});

test("Ignore keyboard autorepeat events in Chrome", () => {
    const { press } = fixture();
    assert.equal(press("F19", { repeat: true }), false);
});

test("Leave ordinary keyboard shortcuts untouched", () => {
    const { press } = fixture();
    assert.equal(press("ArrowLeft"), false);
});

test("Leave function-key combinations untouched", () => {
    const { press } = fixture();
    for (const key of ["altKey", "ctrlKey", "metaKey", "shiftKey"]) {
      assert.equal(press("F19", { [key]: true }), false);
    }
});

test("Avoid seeking in background YouTube tabs", () => {
    const { press, document } = fixture();
    document.visibilityState = "hidden";
    assert.equal(press("F18"), false);
});

test("Skip seek handling during advertisements", () => {
    const { press, player } = fixture();
    player.classList.contains = () => true;
    assert.equal(press("F19"), false);
});

test("Ignore media that has no seekable range", () => {
    const { press, video } = fixture();
    video.seekable.length = 0;
    assert.equal(press("F18"), false);
});

test("Handle YouTube pages with no active player", () => {
    const { press, document } = fixture();
    document.querySelector = () => null;
    assert.equal(press("F19"), false);
});

test("Keep playback unchanged when the seek target is invalid", () => {
    const { press, video } = fixture();
    video.seekable.end = () => NaN;
    assert.equal(press("F19"), false);
    assert.equal(video.currentTime, 20);
});

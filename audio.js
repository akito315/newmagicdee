'use strict';

const soundscape = (() => {
  let context, output, music, effects, timer;
  let muted = false;
  let beat = 0;
  let nextBeat = 0;
  const bpm = 102;
  const eighth = 30 / bpm;
  const chordRoots = [45, 41, 48, 43];
  const melody = [69, null, 64, 67, null, 64, 72, null, 69, null, 65, 69, null, 72, 76, null,
    67, null, 64, 67, 72, null, 76, null, 67, null, 62, 67, null, 71, 74, null];
  const hz = note => 440 * 2 ** ((note - 69) / 12);

  function voice(start, frequency, length, volume, shape, bus, endFrequency = frequency) {
    const oscillator = context.createOscillator();
    const envelope = context.createGain();
    oscillator.type = shape;
    oscillator.frequency.setValueAtTime(frequency, start);
    oscillator.frequency.exponentialRampToValueAtTime(endFrequency, start + length);
    envelope.gain.setValueAtTime(.0001, start);
    envelope.gain.exponentialRampToValueAtTime(volume, start + Math.min(.022, length / 3));
    envelope.gain.exponentialRampToValueAtTime(.0001, start + length);
    oscillator.connect(envelope).connect(bus);
    oscillator.start(start);
    oscillator.stop(start + length + .01);
  }

  function schedule() {
    if (context.state !== 'running') return;
    if (nextBeat < context.currentTime) nextBeat = context.currentTime + .025;
    while (nextBeat < context.currentTime + .17) {
      const step = beat % 32;
      const root = chordRoots[Math.floor(step / 8)];
      if (step % 4 === 0) voice(nextBeat, hz(root - 12), .78, .14, 'sine', music);
      if (step % 8 === 0) {
        for (const interval of [0, 7, 12]) voice(nextBeat, hz(root + interval), 2.1, .04, 'triangle', music);
      }
      if (melody[step]) {
        voice(nextBeat, hz(melody[step]), .48, .06, 'triangle', music);
        voice(nextBeat + eighth, hz(melody[step]), .53, .015, 'sine', music);
      }
      if (step % 4 === 0 || step % 8 === 6) voice(nextBeat, 84, .2, .06, 'sine', music, 36);
      beat++;
      nextBeat += eighth;
    }
  }

  async function start() {
    if (!window.AudioContext && !window.webkitAudioContext) return;
    if (!context) {
      context = new (window.AudioContext || window.webkitAudioContext)();
      output = context.createGain();
      music = context.createGain();
      effects = context.createGain();
      const limiter = context.createDynamicsCompressor();
      output.gain.value = muted ? 0 : .72;
      music.gain.value = .55;
      effects.gain.value = .68;
      music.connect(output);
      effects.connect(output);
      output.connect(limiter).connect(context.destination);
    }
    try {
      await context.resume();
      if (!timer) timer = setInterval(schedule, 55);
    } catch (error) {
      console.warn('AudioContext could not resume', error);
    }
  }

  function toggle() {
    muted = !muted;
    if (output) output.gain.setTargetAtTime(muted ? 0 : .72, context.currentTime, .025);
    return muted;
  }

  function quiet(quietMode) {
    if (music) music.gain.setTargetAtTime(quietMode ? .25 : .55, context.currentTime, .14);
  }

  function play(name, element = 0) {
    if (!context || context.state !== 'running' || muted) return;
    const now = context.currentTime;
    const cue = (freq, length, volume, shape = 'sine', end = freq, delay = 0) =>
      voice(now + delay, freq, length, volume, shape, effects, end);
    switch (name) {
      case 'select': cue(620, .055, .055, 'triangle', 740); break;
      case 'cancel': cue(330, .13, .08, 'triangle', 180); break;
      case 'draw':
        [64, 69, 76].forEach((note, index) => cue(hz(note), .28, .047, 'sine', hz(note), index * .048));
        break;
      case 'cast': {
        const castSounds = [[165, 62, 'sawtooth'], [590, 240, 'sine'], [100, 38, 'triangle'], [840, 320, 'triangle']];
        const [from, to, shape] = castSounds[element];
        cue(from, .35, .13, shape, to);
        cue(from * 2, .18, .055, 'sine', to * 2);
        break;
      }
      case 'mine-land': cue(145,.10,.095,'triangle',46); cue(940,.035,.027,'triangle',310,.012); break;
      case 'hit': cue(190, .11, .105, 'triangle', 92); break;
      case 'hurt': cue(97, .26, .22, 'triangle', 40); break;
      case 'drop': cue(860, .15, .045, 'sine', 1150); break;
      case 'level':
      case 'win':
        [57, 64, 69, 72, 76].forEach((note, index) => cue(hz(note), .52, .095, 'triangle', hz(note), index * .095));
        break;
      case 'lose': cue(150, .85, .18, 'triangle', 47); break;
    }
  }

  return { start, toggle, quiet, play };
})();

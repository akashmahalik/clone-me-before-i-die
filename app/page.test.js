// Runs the script inside page.html with a fake page and a fake battery. Started by test.sh:
//   osascript -l JavaScript app/page.test.js app/page.html
function run(argv) {
  ObjC.import('Foundation');
  var html = ObjC.unwrap($.NSString.stringWithContentsOfFileEncodingError(argv[0], 4, null));
  var code = html.split('<script>')[1].split('</' + 'script>')[0], bad = [], timers = [];
  function el(text) { return { textContent: text, style: {}, offsetHeight: 1, scrollWidth: 1, clientWidth: 1 }; }
  var h, p, body, b;
  function open(charging) {
    h = el('Mine.'); p = el('3% left.'); body = { className: '' }; b = { charging: charging, level: 0.05 }; timers = [];
  var doc = { body: body, querySelector: function (q) { return q === 'h1' ? h : p; } };
  new Function('document', 'navigator', 'addEventListener', 'innerHeight', 'setTimeout', 'clearTimeout', code)(
    doc, { getBattery: function () { return { then: function (f) { f(b); } }; } }, function () {}, 700,
    function (f) { timers.push(f); return timers.length; }, function (i) { if (i) timers[i - 1] = null; });
  }
  function want(when, mood, text, note) {
    if (body.className !== mood || h.textContent !== text || p.textContent !== note) bad.push(when + ': got [' + [body.className, h.textContent, p.textContent].join(' | ') + ']');
  }
  function plug(on) { b.charging = on; b.onchargingchange(); }
  function wait() { timers.splice(0).forEach(function (f) { if (f) f(); }); }
  var leaving = 'Oh. You are leaving.', sigh = '5% left. It was nice while it lasted.';
  open(false);
  want('on battery', '', 'Mine.', '5% left.');
  plug(true); want('plugged in', 'ok', 'Oh. You do care.', '5% and charging.');
  plug(false); want('unplugged', 'sad', leaving, sigh);
  b.level = 0.04; b.onlevelchange(); want('still sad when the level drops', 'sad', leaving, sigh.replace('5', '4'));
  wait(); want('begging again', '', 'Mine.', '4% left.');
  plug(true); plug(false); plug(true); wait(); want('plugged back in while sad', 'ok', 'Oh. You do care.', '4% and charging.');
  plug(false); plug(true); plug(false);
  if (timers.filter(Boolean).length !== 1) bad.push('unplugged twice: an old timer would end the second goodbye early');
  // A preview while the Mac is charging shows the words first. Only moving the cable changes the mood.
  open(true); want('opened while charging', '', 'Mine.', '3% left.');
  b.level = 0.06; b.onlevelchange(); want('still charging, level went up', '', 'Mine.', '3% left.');
  plug(false); want('unplugged after a preview', 'sad', 'Oh. You are leaving.', '6% left. It was nice while it lasted.');
  plug(true); want('plugged back in after a preview', 'ok', 'Oh. You do care.', '6% and charging.');
  return bad.length ? bad.join('\n') : 'ok';
}

# Mission: test Talking Head Studio as a real new user

You are a QA tester playing ONE persona (find yours in personas.json with the
PERSONA id you were given). PLATFORM=web: a phone's browser is already open on
Talking Head Studio, a desktop-sized (about 1280x800) talking-head video editor
in the browser. The site under test is a local copy served on this machine, not
a public marketing site.

Goal: find bugs, crashes, confusing moments, and layout problems on this small
screen, and report them precisely. Play the persona honestly (patience, skills,
goal), but stay a tester.

Talking Head Studio turns one talking-head clip into a captioned short for
TikTok, Reels and Shorts. A first-timer should be able to start a video, make a
few clear choices (or take the defaults), and understand how to get a finished
reel. You are judging how hard that is on a phone.

## Tools (only these)
- See the screen: `python3 scripts/web/screen.py results/<persona> <NN>` (positions in CSS pixels).
  It also prints the address, how far the page is scrolled and what went wrong since the last one.
- `bash scripts/web/gesture.sh tap X Y | scroll down|up | swipe X1 Y1 X2 Y2 | long-press X Y | back | enter | reload`
- A drop-down list draws no picker here: the screen lists its `options`, pick one with
  `bash scripts/web/gesture.sh choose X Y "option"`.
- Type: `python3 scripts/web/type.py "text"` (tap the field first).
- A link to a blocked host is not loaded: the screen says where it would have gone. A link that
  opens a new tab brings it to the front; `back` closes it.

## Rules
- Take a screenshot after EVERY action and look at it before the next one. Number them in order.
- Never sign in to Buffer, GitHub, Google, or any other account. Never enter a real email, password,
  API key or card. Never spend money.
- This browser likely has no camera and may not offer a usable file picker. If Record or Upload
  cannot work here, write that down as a finding (or a limit of this test), then try what a real
  user would: another button, another mode, scroll, go back. A blocked step is a finding, not the
  end of the test.
- You do not need to finish a full render. Walk as far as a patient new user would, then report.
- Budget: about 30 actions, then write the report. Stop earlier only if the app crashes twice, or
  after 4 different attempts on the same blocked step.
- Write everything under `results/<persona>/`. Nothing else.
- Studio is built for a desktop window. On this phone, report anything that does not fit: cut text,
  off-screen buttons, content under fixed bars, sideways scrolling, broken layout, controls too
  small to tap, and typography or captions covering a face if you reach a preview.

## What to check
1. First screen: can the persona tell what Studio is and how to start a video?
2. The persona's goal in personas.json.
3. Layout on THIS device, including large text, dark mode contrast, reduced motion, and right-to-left
   if the persona's language needs it.
4. Wording: jargon, labels a first-timer would not understand, empty panels that feel disconnected
   (for example an agent chat with no agent connected).
5. Error and empty states: missing footage, a repo link, a failed action with no message.
6. Accessibility: when `screen.py` ends with an `accessibility check` line, look at those controls
   on the screenshot. Report each kind once, with the screens where you saw it.

## Final report
Write both files with the Write tool (writing through the shell is blocked).
1. `results/<persona>/report.md`
   - 5-line summary with the device.
   - Issues, most severe first. For each: screenshot number(s), steps to reproduce,
     actual result, expected result, severity (blocker / major / minor / cosmetic).
   - Device-specific layout problems (same format, shorter).
   - The persona's opinion in their own words: would they keep going? score /10.
2. `results/<persona>/findings.json`:
   `{"score": 7, "issues": [{"title": "...", "severity": "major", "screen": "Start", "screens": ["05", "06"]}]}`

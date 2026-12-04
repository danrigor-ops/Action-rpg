# Original Grimhollow soundtrack

The score uses pulse-wave lead and arpeggios, triangle bass and pitched/noise percussion. Ray's D–F–A–G idea appears on the title, in the opening, and again at battle tempo. No samples, copied themes, or external music are used.

| Cue | Role |
| --- | --- |
| Side A (title) | Title and chapter menus |
| After Closing (opening) | 11.5-second one-shot for the animated introduction |
| Splice (transfer) | Tape static, rising pulse and the lift landing, scored to the 5.65-second cutscene |
| Last Repair (melaka) | Shop scenes in Melaka |
| Cinder Road (cinder) | Cinder Ward and wider adventure |
| Under Pressure (furnace) | Furnace, lift, pump house and machinery rooms |
| Boiler Heart (boss) | Basilisk and later boss encounters |
| Rewind (coda) | Completion |

The editable score and synthesizer are in `tools/compose_music.py`. Regenerate these OGGs with Python 3 plus FFmpeg with libvorbis, from the project directory: `python3 tools/compose_music.py`. Pass a cue name after the command to regenerate just that OGG. Godot only needs the finished tracks; no tools or plug-ins are needed to play. The music mixer crossfades room groups and lowers music beneath dialogue and pause. **P** toggles music without affecting game sound effects.

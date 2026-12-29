# Hollow Bell

Original fictional 2D tactical-pause RTS encounter. A giant resonant bell locks a pulse onto the village beacon even as a tuner approaches it. Save the beacon and silence the bell by coordinating two named crew. All visuals and narrative are original procedural artwork; no outside assets, music, or audio.

## Controls
- Left-click either unit or roster row, or 1 / 2; Shift-click adds/removes; Tab selects living crew.
- Right-click on field to set destinations. Selected crew show their order lines. Group orders spread vertically.
- Space pauses/resumes. Pause freezes warnings, target, integrity and positions; new orders are visible but no unit moves until resumed.
- R restarts, including all health, warning and orders.

## Encounter
- A five-second radial pink pulse locks the **beacon** independently of Lark. Sable must be within the cyan ward radius at impact. Unwarded hits cost one of two beacon integrity points.
- A four-second horizontal pink sweep locks the center lane; move both crew outside its marked rectangle before impact. Each caught unit loses one of two endurance points.
- Between warnings, the bell is exposed. Lark automatically tunes it while inside the large circle (the Warden only shields). Reduce the bell's resonance to zero before the beacon or tuner falls.
- Example: while initially paused, send Lark near (520,350) and Sable to (152,295), then resume. When CENTER SWEEP is telegraphed, pause and send Lark to (592,252), outside the lane but still in the tuning circle; Sable can remain where she is. Resume.

Open project.godot in Godot 4.8 and F5. Web: serve extracted folder locally (`python -m http.server 8000`). Linux: run its executable. Engine notices: GODOT_NOTICES.txt. No prior source reused.

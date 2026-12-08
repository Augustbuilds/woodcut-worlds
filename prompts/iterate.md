# Follow-up prompts that work

The first answer is rarely the final plate. Send the one that matches what you see.
Each fixes one thing, which keeps the model from rewriting what already works.

### It doesn't compile
````text
The compiler says:
<paste the error lines exactly — line numbers already point into your plate>
Fix only that. Reply with the whole corrected plate.
````

### The loop jumps at 12 s
````text
The loop jumps when it wraps. Audit every use of t and T: each motion must be sin/cos of an
integer multiple of T, or fract(t/L*N) with integer N for things that travel — and travellers
must be off-frame when they wrap. Remove any noise that scrolls in a straight line; sample it
on a circle instead. List what you changed, then the whole plate.
````

### It looks like a gradient, not a print
````text
Too smooth — it reads as a digital gradient. Replace every smooth tonal mix with carving:
lines() whose phase follows each form, stip() for skies and haze, halft() for big fields.
Each pixel should be one of my inks or a mix of exactly two.
````

### The hero doesn't read
````text
At phone size the <subject> gets lost. Give it a clean ink outline, push the background
one step darker around it, and make its lines thinner (lighter) on the lit side so it pops.
````

### Too busy
````text
Too busy. Keep the hero, the ground and one framing element. Cut or simplify the rest,
and widen the line spacing on anything far away.
````

### Make the light tell the story
````text
Make <light source> the story: it should thin the ink on every surface within ~0.15 of it,
put a broken reflection in the water below, and flicker with sin(7T)+sin(11T).
````

### It's slow
````text
It drops frames at 1080×1920. Cut fbm calls per pixel to ~6 on average, put bounding checks
around every layer that only covers part of the frame, and cap loops at 24.
````

### More life
````text
Add two more independent motions at different speeds (for example sway at 1T and a flicker
at 7T) on small elements, without touching the hero's motion.
````

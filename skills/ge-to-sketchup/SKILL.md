# Google Earth Placemark → SketchUp Camera Converter

Converts Google Earth "Edit Placemark → View" parameters into a SketchUp camera
(eye / target / up vectors) and generates a Ruby Console snippet to apply it.

## Trigger phrases
- "convert Google Earth placemark to SketchUp"
- "match SketchUp camera to Google Earth view"
- "GE to SketchUp camera"
- "translate placemark to scene"

## Output
A single-file HTML artifact containing:
- Input form mirroring the GE "Edit Placemark → View" dialog
- Live conversion math
- Copyable SketchUp Ruby snippet
- Copyable Python helper script

## Math summary
Google Earth LookAt → SketchUp Camera (Z-up, metres):

```
heading_rad = heading * π/180   # 0=North, clockwise
tilt_rad    = tilt    * π/180   # 0=nadir, 90=horizontal

# Camera eye offset from target in ENU (East, North, Up):
E = -range * sin(tilt_rad) * sin(heading_rad)
N = -range * sin(tilt_rad) * cos(heading_rad)
U =  range * cos(tilt_rad)

# Camera up-vector in ENU:
up_E = cos(tilt_rad) * sin(heading_rad)
up_N = cos(tilt_rad) * cos(heading_rad)
up_U = sin(tilt_rad)

# SketchUp axes (Z-up, Y=North, X=East):
eye    = target + [E, N, U]
target = [0, 0, 0]   (or user-defined origin)
up     = [up_E, up_N, up_U]
```

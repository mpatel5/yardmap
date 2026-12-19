# YardMap

An iPhone app that measures a property by walking it.

You press **Start**, walk the perimeter, and the app records your GPS track as a
polygon. Then you walk around anything that should not count — the house, a
shed, the driveway, a pool — and each of those becomes an exclusion polygon
subtracted from the total. The result is the usable yard area, in square feet,
square metres or acres.

Built as the final project for Apple App Development I (Community College of
Philadelphia, summer 2025).

## How it works

- **Tracking.** `CLLocationManager` streams position updates while recording.
  Points are appended to either the outer polygon or the current inner polygon,
  and drawn on an `MKMapView` as they arrive, so you can see the shape close.
- **Area.** Coordinates are projected to `MKMapPoint`s and the area comes from
  the shoelace formula, then converted to square metres using the map's
  metres-per-point at that latitude. Inner polygons are computed the same way
  and subtracted.
- **Distance.** Summed `CLLocation` distances between consecutive perimeter
  points, which gives the walked distance rather than the straight-line
  boundary.
- **Units.** A segmented control switches the result between square feet,
  square metres and acres.

## Why

I wanted a straight answer to how much lawn I actually have, minus the house and
the driveway, without pacing it out or trusting a satellite estimate. Walking the
boundary is the one measurement a phone can take directly.

## Limitations

- Accuracy is bounded by consumer GPS. Tree cover and tight corners both hurt,
  and small yards suffer most because the error is a larger fraction of the area.
- The shoelace formula assumes a simple, non-self-intersecting polygon. Crossing
  your own path produces a wrong number rather than an error.
- No persistence: measurements are lost when the app closes.
- Exclusion polygons are assumed to sit inside the outer boundary and not to
  overlap each other.

## Build

Open `YardMap.xcodeproj` in Xcode and run on a device. Location permission is
required, and the simulator will not produce a useful track.

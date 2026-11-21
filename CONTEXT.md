# Pocket Lighthouse

An offline logic game about aiming lighthouses to satisfy every buoy on a grid.

## Language

**Level**:
A fixed grid of lighthouses, buoys, cliffs, and water, with a starting direction
for each lighthouse.

**Lighthouse**:
A fixed source that points north, east, south, or west. A turn rotates it a
quarter turn clockwise.

**Beam**:
The straight path from a lighthouse in its current direction. It crosses water,
lighthouses, and buoys and ends at the first cliff or the board's edge.

**Cliff**:
A fixed tile that blocks any beam entering it.

**Buoy**:
A fixed target with an exact beam count. A zero-buoy must stay dark, and a
two-beam buoy requires two simultaneous beams.

**Solved**:
The current directions satisfy every buoy's count.

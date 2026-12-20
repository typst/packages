// Public interface of threedee. Everything not listed here is private.

#import "src/vectors.typ": (
  vec-add, vec-sub, vec-scale, dot-product, cross-product, norm, normalize,
  rotate-around, col,
)
#import "src/intersections.typ": (
  plane-from-point, plane-from-points, intersect-lines, intersect-line-plane,
  intersect-planes,
)
#import "src/drawing.typ": (
  coord-system, point, vector, line-param, plane-param, plane-normal,
  plane-intercept, tetrahedron, pyramid, cuboid,
)

/* Minimal Linux-side stand-in for the macOS SDK's IOKit/graphics/IOGraphicsTypes.h.
 * IOHIDTypes.h includes it for IOGPoint/IOGBounds only; the kernel tree's fakeroot does not ship it. */
#ifndef _IOKIT_IOGRAPHICS_TYPES_H
#define _IOKIT_IOGRAPHICS_TYPES_H
#include <IOKit/IOTypes.h>
typedef SInt32 IOFixed;
typedef SInt16 IOFixed16;
typedef struct _IOGPoint { IOFixed x; IOFixed y; } IOGPoint;
typedef struct _IOGSize { IOFixed width; IOFixed height; } IOGSize;
typedef struct _IOGRect { IOGPoint origin; IOGSize size; } IOGRect;
typedef struct _IOGBounds { int32_t minx; int32_t miny; int32_t maxx; int32_t maxy; } IOGBounds;
#endif

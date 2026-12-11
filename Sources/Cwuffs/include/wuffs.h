#ifndef CWUFFS_H
#define CWUFFS_H

#include "../wuffs/release/c/wuffs-v0.4.c"

// Wuffs defines these as casts, e.g. `((wuffs_base__pixel_blend)0)`, which Swift doesn't import.
static const wuffs_base__pixel_blend CWUFFS_PIXEL_BLEND_SRC = WUFFS_BASE__PIXEL_BLEND__SRC;
static const wuffs_base__pixel_blend CWUFFS_PIXEL_BLEND_SRC_OVER = WUFFS_BASE__PIXEL_BLEND__SRC_OVER;

#endif

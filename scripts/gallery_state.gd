class_name GalleryState
extends RefCounted

## Small autoload-free state holder shared across menu and gameplay scenes.
## Static members persist for the whole game session.

static var sensitivity_base := 0.0023
static var sensitivity_scale := 1.0
static var paused := false
static var panel_open := false

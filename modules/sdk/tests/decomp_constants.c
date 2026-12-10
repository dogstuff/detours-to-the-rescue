// Compile this fixture against the distributed single header.
#include <dttr_sdk.h>

#ifdef DTTR_SDK_ENABLE_UNSTABLE
_Static_assert(
	DTTR_PCDOGS_ACTOR_BEHAVIOR_FORCE_ALTERNATE_LOD == UINT32_C(0x80000000),
	"high flag bit"
);
_Static_assert(
	DTTR_PCDOGS_ACTOR_ROOT_MOTION_LEFT == DTTR_PCDOGS_ACTOR_BEHAVIOR_MOVING_LEFT,
	"actor alias"
);
_Static_assert(
	DTTR_PCDOGS_ANIM_CTRL_STATE_MODE_MASK == UINT32_C(0x1e000000),
	"combined mask"
);
_Static_assert(
	DTTR_PCDOGS_UI_PACK_POSITION(3, 2) == ((2 << DTTR_PCDOGS_UI_PACKED_Y_SHIFT) | 3),
	"packed position"
);
_Static_assert(
	_Generic(DTTR_PCDOGS_MATH_Q6_SCALE_LONG_DOUBLE, long double: 1, default: 0),
	"scale type"
);
_Static_assert(
	_Generic(
		DTTR_PCDOGS_SIGNAL_NODE_UNLINKED,
		DTTR_PCDOGS_T_Signal_TimedEventNode *: 1,
		default: 0
	),
	"signal sentinel type"
);
#elif defined(DTTR_PCDOGS_ACTOR_BEHAVIOR_FORCE_ALTERNATE_LOD)
#error "decomp constants require DTTR_SDK_ENABLE_UNSTABLE"
#endif

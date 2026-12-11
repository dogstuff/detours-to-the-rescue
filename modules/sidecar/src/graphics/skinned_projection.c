#include "hooks_private.h"
#include "sidecar_hook_sigs.h"
#include "sidecar_private.h"

// Indexed like the native projected sprite workspace. Only vertices tagged by
// the full-weight branch are read. Scene_FinalizeNodeRender clears the tag with
// the other vertex states after each mesh.
_Static_assert(sizeof(DTTR_PCDOGS_T_Math_Vec3F) == 12, "skin projection assembly stride");
DTTR_PCDOGS_T_Math_Vec3F dttr_skin_view[DTTR_SKIN_VIEW_CAPACITY];
void *dttr_skin_view_resume;
extern void dttr_skin_view_join(void);

static DTTR_PCDOGS_F_Bone_TransformWeightedVerticesForRender_proto transform_original;
static const DTTR_PCDOGS_T_Math_Matrix3x3I16 *view_matrix;
static DTTR_PCDOGS_T_Graphics_SpriteVertexData (*skin_workspace)[DTTR_SKIN_VIEW_CAPACITY];
static const int32_t *translation_x, *translation_y, *translation_z;

// Match the rigid renderer's i386 multiply/add, arithmetic shift, and Q6 store.
static float view_coordinate(
	int16_t a,
	int16_t b,
	int16_t c,
	DTTR_PCDOGS_T_Math_Vec3I16 p,
	int32_t translation
) {
	uint32_t dot = (uint32_t)(a * p.x) + (uint32_t)(b * p.y) + (uint32_t)(c * p.z);
	int32_t rotated = (int32_t)dot >> 10;
	return (int32_t)((uint32_t)rotated + (uint32_t)translation) * (1.0f / 64.0f);
}

static void __cdecl transform_weighted_vertices(
	DTTR_PCDOGS_T_Scene_Node *node,
	DTTR_PCDOGS_T_Submesh_RenderSpan *span,
	const DTTR_PCDOGS_T_Math_TransformQ12Q6 *world
) {
	// Spans with no rigid polygons set up their bone-to-view transform inside
	// the original function. Sample it after that setup, before the next bone.
	transform_original(node, span, world);
	const DTTR_PCDOGS_T_Math_Matrix3x3I16 *m = view_matrix;
	// A repeated index takes its final contribution from the original pass.
	// Walk backwards so a later full weight claims the slot first.
	for (int i = span->weighted_vertex_count; i-- > 0;) {
		const DTTR_PCDOGS_T_Bone_WeightedVertex
			*v = &node->weighted_vertices[span->weighted_vertex_start_index + i];

		unsigned index = (unsigned)v->vertex_index;

		if (v->weight_q12 == 0x1000 && index < DTTR_ARRAY_COUNT(dttr_skin_view)
			&& (*skin_workspace)[index].vertex_state == 2) {
			dttr_skin_view[index] = (DTTR_PCDOGS_T_Math_Vec3F){
				.x = view_coordinate(m->m00, m->m01, m->m02, v->local_pos, *translation_x),
				.y = view_coordinate(m->m10, m->m11, m->m12, v->local_pos, *translation_y),
				.z = view_coordinate(m->m20, m->m21, m->m22, v->local_pos, *translation_z),
			};

			(*skin_workspace)[index].vertex_state = DTTR_SKIN_BONE_PROJECTED;
		}
	}
}

bool dttr_skinned_projection_install(
	const DTTR_Mods_Context *ctx,
	DTTR_Core_PatchGroup **group
) {
	skin_workspace = DTTR_PCDOGS_D_Graphics_SpriteVertexWorkspace->Ptr();
	view_matrix = DTTR_PCDOGS_D_Graphics_SetPolygonUVs_CameraTransformMatrix->Ptr();
	translation_x = DTTR_PCDOGS_D_Graphics_RenderPolygonMesh_NodeViewTranslationX->Ptr();
	translation_y = DTTR_PCDOGS_D_Graphics_RenderPolygonMesh_NodeViewTranslationY->Ptr();
	translation_z = DTTR_PCDOGS_D_Graphics_RenderPolygonMesh_NodeViewTranslationZ->Ptr();
	if (!skin_workspace || !view_matrix || !translation_x || !translation_y
		|| !translation_z) {
		DTTR_LOG_ERROR("Cannot resolve the skinned mesh view transform");
		return false;
	}
	const DTTR_PCDOGS_T_Patch_Spec patches[] = {
		DTTR_PCDOGS_F_Bone_TransformWeightedVerticesForRender
			->PatchSpec(true, transform_weighted_vertices, &transform_original),
		{
			.kind = DTTR_PCDOGS_PATCH_TARGET,
			.required = true,
			.target = {
				.kind = DTTR_TARGET_AOB_HOOK,
				.aob = DTTR_SIDECAR_AOB_SKIN_VIEW_JOIN,
				.prologue_size = 6,
				.detour = dttr_skin_view_join,
				.out_original = &dttr_skin_view_resume,
			},
		},
	};
	return dttr_sidecar_install_pcdogs_patch_group(
		ctx,
		"sidecar/skinned-projection",
		patches,
		DTTR_ARRAY_COUNT(patches),
		group
	);
}

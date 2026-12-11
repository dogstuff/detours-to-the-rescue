#include "graphics_com_private.h"
#include "hooks_private.h"
#include "sidecar_private.h"

static DTTR_PCDOGS_F_UI_UpdateAndRenderSprites_proto graphics_ui_sprites_original;
static DTTR_PCDOGS_F_Graphics_RenderTexturedQuad_proto graphics_textured_quad_original;
static DTTR_PCDOGS_F_Graphics_RenderTexturedQuadMaterialSize_proto
	graphics_material_size_quad_original;
static DTTR_PCDOGS_F_UI_RenderText_proto graphics_render_text_original;
static DTTR_PCDOGS_F_UI_RenderFixedAdvanceTextInternational_proto
	graphics_render_fixed_advance_text_original;

static unsigned brightness_depth;

static void begin_ps1_brightness(void) {
	if (brightness_depth++ == 0) {
		dttr_graphics_com_set_ps1_brightness(true);
	}
}

static void end_ps1_brightness(void) {
	if (--brightness_depth == 0) {
		dttr_graphics_com_set_ps1_brightness(false);
	}
}

// Draws the package UI sprites with PS1 sprite brightness.
static void __cdecl graphics_hook_ui_sprites_callback() {
	begin_ps1_brightness();

	graphics_ui_sprites_original();

	end_ps1_brightness();
}

// Draws a fixed-advance gradient text glyph with PS1 sprite brightness.
static void __cdecl graphics_hook_textured_quad_callback(
	uint32_t packed_xy,
	DTTR_PCDOGS_T_Material_TableEntry *material,
	uint32_t render_flags,
	uint32_t top_color,
	uint32_t bottom_color,
	int32_t quad_size
) {
	begin_ps1_brightness();
	graphics_textured_quad_original(
		packed_xy,
		material,
		render_flags,
		top_color,
		bottom_color,
		quad_size
	);
	end_ps1_brightness();
}

// Draws a proportional gradient text glyph with PS1 sprite brightness.
static void __cdecl graphics_hook_material_size_quad_callback(
	uint32_t packed_xy,
	DTTR_PCDOGS_T_Material_TableEntry *material,
	uint32_t render_flags,
	uint32_t top_color,
	uint32_t bottom_color
) {
	begin_ps1_brightness();
	graphics_material_size_quad_original(
		packed_xy,
		material,
		render_flags,
		top_color,
		bottom_color
	);
	end_ps1_brightness();
}

static void __cdecl graphics_hook_render_text_callback(
	uint32_t packed_xy,
	const char *text,
	uint32_t text_flags,
	void *font_context
) {
	begin_ps1_brightness();

	graphics_render_text_original(packed_xy, text, text_flags, font_context);

	end_ps1_brightness();
}

static void __cdecl graphics_hook_render_fixed_advance_text_callback(
	uint32_t packed_xy,
	const char *text,
	uint32_t text_flags,
	void *font_context,
	uint32_t glyph_advance
) {
	begin_ps1_brightness();

	graphics_render_fixed_advance_text_original(
		packed_xy,
		text,
		text_flags,
		font_context,
		glyph_advance
	);

	end_ps1_brightness();
}

#define BRIGHTNESS_HOOK(symbol, hook)                                                    \
	DTTR_PCDOGS_F_##symbol                                                               \
		->PatchSpec(false, graphics_hook_##hook##_callback, &graphics_##hook##_original)

static bool uses_international_text(void) {
	return DTTR_PCDOGS_F_UI_RenderFixedAdvanceTextInternational->IsResolved()
		   || DTTR_PCDOGS_F_UI_UpdateAndRenderSpritesInternational->IsResolved();
}

// Installs the PS1 sprite brightness hooks. Each hook is optional.
bool dttr_ps1_brightness_install(
	const DTTR_Mods_Context *ctx,
	DTTR_Core_PatchGroup **group
) {
	const DTTR_PCDOGS_T_Patch_Spec english[] = {
		BRIGHTNESS_HOOK(UI_UpdateAndRenderSprites, ui_sprites),
		BRIGHTNESS_HOOK(Graphics_RenderTexturedQuad, textured_quad),
		BRIGHTNESS_HOOK(Graphics_RenderTexturedQuadMaterialSize, material_size_quad),
	};

	// EU/SC text routines can draw either gradient quads or explicit-font sprites.
	const DTTR_PCDOGS_T_Patch_Spec international[] = {
		BRIGHTNESS_HOOK(UI_UpdateAndRenderSpritesInternational, ui_sprites),
		BRIGHTNESS_HOOK(UI_RenderFixedAdvanceTextInternational, render_fixed_advance_text),
		BRIGHTNESS_HOOK(UI_RenderText, render_text),
	};
	const bool use_international = uses_international_text();

	return dttr_sidecar_install_pcdogs_patch_group(
		ctx,
		"sidecar/graphics-ps1-sprite-brightness",
		use_international ? international : english,
		use_international ? DTTR_ARRAY_COUNT(international) : DTTR_ARRAY_COUNT(english),
		group
	);
}

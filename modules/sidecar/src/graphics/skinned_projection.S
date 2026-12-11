/* Graphics_RenderSpritePolygons has just filled one view-space XYZ triplet.
 * EDI indexes both vertex workspaces, ESI points to the triplet's Y, and the
 * second argument is the transformed-vertex base. EAX and ECX are overwritten
 * by the two instructions replayed in the trampoline. */
#include "sidecar_hook_sigs.h"

.intel_syntax noprefix
.text
.globl _dttr_skin_view_join
_dttr_skin_view_join:
    cmp edi, DTTR_SKIN_VIEW_CAPACITY
    jae 1f
    lea ecx, [edi + edi*2]
    mov eax, [ebp + 0x0c]
    cmp byte ptr [eax + ecx*4 + 0x0b], DTTR_SKIN_BONE_PROJECTED
    jne 1f
    mov eax, [_dttr_skin_view + ecx*4]
    mov [esi - 4], eax
    mov eax, [_dttr_skin_view + ecx*4 + 4]
    mov [esi], eax
    mov eax, [_dttr_skin_view + ecx*4 + 8]
    mov [esi + 4], eax
1:
    jmp dword ptr [_dttr_skin_view_resume]

// SPDX-License-Identifier: BSD-2-Clause-Patent
// Compatibility hooks for the pinned UniXNU drivers on OPD2513 (macOS 27.3 / 26C5035r).
//
// The pinned UniXNU drivers (ArmCpu, GopFramebuffer, Adreno740, RamBlock, AppleKeyStoreState) reference a handful of
// board hooks and telemetry symbols that the newer UniXNU-sheng board package provides but the iceland archive set did
// not yet define. Each weak-import reference that is address-taken produces an authenticated GOT slot, so the final
// kernel link needs a definition even when the code path is optional. The definitions here are deliberately minimal;
// they will be replaced when the authoritative board diff is applied.

#include <stdint.h>
#include <stddef.h>

extern "C" {

// --- ArmCpu PSCI idle hook slots (installed by ArmCpu::start when armcpu-psci-idle != 0; only called by the board XNU
// sleep patch, which this image does not apply, so NULL-initialised storage is sufficient and inert). ---
void (*arm64_platform_idle_enter_hook)(void) = nullptr;
void (*arm64_platform_idle_resume_hook)(void) = nullptr;

// --- Power / display state words read by ArmCpu::psciIdleEnter (inert without the hook) and by power telemetry. ---
volatile uint32_t sheng_system_sleeping = 0u;
volatile uint32_t native_external_display_active = 0u;
volatile uint32_t native_legacy_panel_off = 0u;

// ArmCpu::psciIdleEnter also asks whether a GPU render is active; without the scheduler hook, report none.
bool sheng_sched_has_active_gpu_render(void) { return false; }
// AdrenoPublish notifies the scheduler when a GPU client thread runs; the stock XNU scheduler has no such hook.
void sheng_sched_note_gpu_client_thread(void) {}

// --- PSCI idle/sleep telemetry counters read by IcelandBatteryProbe / IcelandDwc3 (diagnostics only). ---
volatile uint64_t armcpu_psci_idle_entries[8] = {};
volatile uint32_t armcpu_psci_idle_fails[8] = {};
volatile uint32_t armcpu_sleep_psci_entries = 0u;
volatile uint32_t armcpu_sleep_psci_depth = 0u;
void armcpu_psci_idle_hold(uint32_t bit, bool hold) { (void)bit; (void)hold; }

// --- Kernel PGO runtime (normally compiler-rt InstrProfiling): OSKext.cpp references these in OSKextGrabPgoData. ---
uint64_t __llvm_profile_get_size_for_buffer_internal(const char *, const char *, const char *, const char *, const char *,
                                                      const char *, const char *, const char *, const char *, const char *,
                                                      const char *, const char *) { return 0; }
int __llvm_profile_write_buffer_internal(char *, const char *, const char *, const char *, const char *, const char *,
                                         const char *, const char *, const char *) { return 45; /* ENOTSUP */ }

}

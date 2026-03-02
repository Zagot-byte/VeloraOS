#!/usr/bin/env -S bash -e
# shellcheck disable=SC2001
# ╔══════════════════════════════════════════════════════════════════╗
# ║         Velora OS Installer — Main Entry Point                   ║
# ║         Pure-bash ANSI TUI — no whiptail, no dialog              ║
# ╚══════════════════════════════════════════════════════════════════╝

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib/colors.sh"
source "$SCRIPT_DIR/lib/ui.sh"
source "$SCRIPT_DIR/lib/checkpoints.sh"
source "$SCRIPT_DIR/lib/stage1_input.sh"
source "$SCRIPT_DIR/lib/stage2_disk.sh"
source "$SCRIPT_DIR/lib/stage3_install.sh"
source "$SCRIPT_DIR/lib/stage4_config.sh"
source "$SCRIPT_DIR/lib/stage5_users.sh"
source "$SCRIPT_DIR/lib/stage6_post.sh"

# ── Boot the TUI ─────────────────────────────────────────────────────────────
ui_init
HEADER_ROW=1
draw_header
_STAGE_BAR_ROW=$HEADER_ROW
CONTENT_ROW=$(( _STAGE_BAR_ROW + 4 ))
_STATUS_LINE=$CONTENT_ROW

# Show resume panel if any checkpoint exists
show_progress

# ─── STAGE 1: User Input ─────────────────────────────────────────────────────
ui_stage_refresh 1 "Stage 1 — Installation Settings"
if ! done_check "stage1_input"; then
    until keyboard_selector; do : ; done
    until disk_selector;     do : ; done
    until lukspass_selector; do : ; done
    until kernel_selector;   do : ; done
    until network_selector;  do : ; done
    until locale_selector;   do : ; done
    until hostname_selector; do : ; done
    until userpass_selector; do : ; done
    until rootpass_selector; do : ; done
    mark_done "stage1_input"
else
    ui_status_info "Stage 1 already complete, skipping..."
fi

# ─── STAGE 2: Disk Setup ─────────────────────────────────────────────────────
ui_stage_refresh 2 "Stage 2 — Disk Setup"
if ! done_check "stage2_disk"; then
    until stage2_disk; do
        ui_error "Disk Setup Failed" "Something went wrong or you quit. Press Enter to retry."
    done
    mark_done "stage2_disk"
else
    ui_status_info "Stage 2 already complete, skipping..."
fi

# ─── STAGE 3: Base Install ───────────────────────────────────────────────────
ui_stage_refresh 3 "Stage 3 — Base System Install"
if ! done_check "stage3_install"; then
    until stage3_install; do
        ui_error "Install Failed" "pacstrap or network issue. Press Enter to retry."
    done
    mark_done "stage3_install"
else
    ui_status_info "Stage 3 already complete, skipping..."
fi

# ─── STAGE 4: System Config ──────────────────────────────────────────────────
ui_stage_refresh 4 "Stage 4 — System Configuration"
if ! done_check "stage4_config"; then
    until stage4_config; do
        ui_error "Config Failed" "chroot configuration failed. Press Enter to retry."
    done
    mark_done "stage4_config"
else
    ui_status_info "Stage 4 already complete, skipping..."
fi

# ─── STAGE 5: Users ──────────────────────────────────────────────────────────
ui_stage_refresh 5 "Stage 5 — User Accounts"
if ! done_check "stage5_users"; then
    until stage5_users; do
        ui_error "User Setup Failed" "Failed to create users. Press Enter to retry."
    done
    mark_done "stage5_users"
else
    ui_status_info "Stage 5 already complete, skipping..."
fi

# ─── STAGE 6: Post Install ───────────────────────────────────────────────────
ui_stage_refresh 6 "Stage 6 — Post-Install"
if ! done_check "stage6_post"; then
    until stage6_post; do
        ui_error "Post Install Failed" "Something went wrong. Press Enter to retry."
    done
    mark_done "stage6_post"
else
    ui_status_info "Stage 6 already complete, skipping..."
fi

# ─── DONE ────────────────────────────────────────────────────────────────────
ui_completion_screen
ui_cleanup

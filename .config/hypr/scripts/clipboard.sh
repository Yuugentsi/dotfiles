#!/usr/bin/env bash
# bind_exec("SUPER + V", "$HOME/.config/hypr/scripts/clipboard.sh")
# bind_exec("ALT + V",   "$HOME/.config/hypr/scripts/clipboard.sh images")
#
# exec("$HOME/.config/hypr/scripts/clipboard.sh daemon")
HISTORY_LIMIT="${CLIPBOARD_HISTORY_LIMIT:-80}"
IMAGE_LIMIT="${CLIPBOARD_IMAGE_LIMIT:-50}"
CACHE_DIR="$HOME/.cache/scripts/clipboard"
PINNED_FILE="$CACHE_DIR/pinned"
LAST_IMAGE_FILE="$CACHE_DIR/last_image"
RESUME_IMAGE="${CLIPBOARD_RESUME_IMAGE:-true}"
SEP=$'\x1f'

clip_notify() {
    if command -v notify-send >/dev/null; then
        notify-send -e -t 2000 "󰅍  Clipboard" "$1"
    else
        hyprctl notify -1 2000 0 "󰅍  $1" >/dev/null
    fi
}

text_history() {
    cliphist list 2>/dev/null | awk -F'\t' -v limit="$HISTORY_LIMIT" -v sep="$SEP" '
        $2 ~ /^<meta/ || index($2, "[[ binary data") { next }
        { printf "%s   %s%s", $1, substr($2, 1, 100), sep; if (++n >= limit) exit }
    '
}

run_clipboard_manager() {
    pkill -x rofi 2>/dev/null

    local history
    history=$(text_history)
    if [[ -z "$history" ]]; then
        clip_notify "History is empty"
        return
    fi

    local count
    count=$(printf '%s' "$history" | awk -v RS="$SEP" 'END { print NR }')
    local wipe_option="Clear History ($count)"

    local pinned=""
    mkdir -p "$CACHE_DIR"
    [[ -s "$PINNED_FILE" ]] && pinned=$(awk -v sep="$SEP" 'NF { printf "📌   %s%s", $0, sep }' "$PINNED_FILE")

    local selected
    selected=$(printf '%s' "$wipe_option$SEP$pinned$history" | rofi -dmenu -i -no-show-icons -sep "$SEP" \
        -theme-str 'listview { columns: 1; lines: 12; fixed-height: true; dynamic: false; }' \
        -p "󰅍 Clipboard")
    [[ -z "$selected" ]] && return

    local text
    case "$selected" in
        "$wipe_option"*)
            cliphist wipe
            clip_notify "History cleared"
            ;;
        "📌 "*)
            text=$(sed -E 's/^📌[[:space:]]+//' <<< "$selected")
            [[ -n "$text" ]] && printf '%s' "$text" | wl-copy
            ;;
        pin[[:space:]]*)
            text=$(sed -E 's/^pin[[:space:]]+//' <<< "$selected")
            printf '%s\n' "$text" >> "$PINNED_FILE"
            printf '%s' "$text" | wl-copy
            clip_notify "Pinned"
            ;;
        unpin[[:space:]]*)
            text=$(sed -E 's/^unpin[[:space:]]+//' <<< "$selected")
            if [[ -f "$PINNED_FILE" ]]; then
                grep -vFx -- "$text" "$PINNED_FILE" > "$PINNED_FILE.tmp"
                mv "$PINNED_FILE.tmp" "$PINNED_FILE"
            fi
            clip_notify "Unpinned"
            ;;
        delet[[:space:]]*|delete[[:space:]]*)
            text=$(sed -E 's/^delete?[[:space:]]+//' <<< "$selected")
            cliphist list 2>/dev/null | grep -av $'\t<meta' | grep -iF -- "$text" | cliphist delete
            ;;
        "del images")
            local images
            images=$(cliphist list 2>/dev/null | grep -F "[[ binary data")
            [[ -n "$images" ]] && cliphist delete <<< "$images"
            clip_notify "$(grep -c . <<< "$images") images deleted"
            ;;
        *)
            local id=${selected%%[^0-9]*}
            if [[ -n "$id" ]]; then
                cliphist decode "$id" | wl-copy
                clip_notify "Copied"
            fi
            ;;
    esac
}

run_clipboard_daemon() {
    pkill -f "wl-paste.*watch" 2>/dev/null
    sleep 0.2
    wl-paste --watch bash -c '
        tmp=$(mktemp)
        cat > "$tmp"
        mime=$(file --mime-type -b "$tmp" 2>/dev/null)
        if [[ "$mime" != image/* ]]; then
            cliphist store < "$tmp"
        fi
        rm -f "$tmp"
    ' >/dev/null 2>&1 &
    for mime in image/png image/jpeg image/gif image/webp image/bmp; do
        wl-paste --type "$mime" --watch cliphist store >/dev/null 2>&1 &
    done
}

run_clipboard_images() {
    local tmp_dir="$CACHE_DIR/images"
    rm -rf "$tmp_dir"
    mkdir -p "$tmp_dir"

    local -A id_of=()
    local files=() start_path="" last_id id ext path
    last_id=$(cat "$LAST_IMAGE_FILE" 2>/dev/null)

    while read -r id ext; do
        path="$tmp_dir/$id.$ext"
        cliphist decode "$id" > "$path" &
        files+=("$path")
        id_of[$path]=$id
        [[ "$id" == "$last_id" ]] && start_path=$path
    done < <(cliphist list 2>/dev/null | awk -F'\t' -v limit="$IMAGE_LIMIT" '
        index($2, "[[ binary data") { split($2, f, " "); print $1, f[6]; if (++n >= limit) exit }
    ')
    wait

    if (( ${#files[@]} == 0 )); then
        clip_notify "No images in history"
        rm -rf "$tmp_dir"
        return
    fi

    local ordered=("${files[@]}")
    if [[ "$RESUME_IMAGE" == "true" && -n "$start_path" ]]; then
        ordered=("$start_path")
        for path in "${files[@]}"; do
            [[ "$path" != "$start_path" ]] && ordered+=("$path")
        done
    fi
    swayimg "${ordered[@]}"

    local deleted=""
    for path in "${files[@]}"; do
        [[ -f "$path" ]] || deleted+="${id_of[$path]}"$'\t\n'
    done
    [[ -n "$deleted" ]] && printf '%s' "$deleted" | cliphist delete 2>/dev/null

    rm -rf "$tmp_dir"
}

case "${1:-}" in
    daemon) run_clipboard_daemon ;;
    images) run_clipboard_images ;;
    *)      run_clipboard_manager ;;
esac

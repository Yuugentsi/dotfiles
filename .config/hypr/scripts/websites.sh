#!/usr/bin/env bash

if [[ -z $BROWSER ]]; then
    for b in librewolf zen-browser brave-origin firefox chromium; do
        command -v "$b" &>/dev/null && { BROWSER=$b; break; }
    done
fi

# ----- cache -----
MANGA_DIR="${HOME}"
MANGA_CACHE_DIR="$HOME/.cache/scripts/manga"
MANGA_CACHE_FILE="$MANGA_CACHE_DIR/cache.txt"
MANGA_CACHE_MTIME="$MANGA_CACHE_DIR/cache-mtime.txt"
MANGA_HISTORY="$MANGA_CACHE_DIR/history.txt"



FILES_CACHE_DIR="$HOME/.cache/scripts/files"
FILES_CACHE_FILE="$FILES_CACHE_DIR/cache.txt"
FILES_CACHE_MTIME="$FILES_CACHE_DIR/cache-mtime.txt"
FILES_HISTORY="$FILES_CACHE_DIR/history.txt"
FILES_LIMIT=5000
TEXT_FILE_PATTERN=$'^file\t.*\.(sh|txt|py|lua|json|js|ts|css|html|conf|md|rs|toml|xml|yaml|yml|ini|c|cpp|h|hpp|go|java|rb|php|sql|fish|log|desktop|service|bash|zsh|vim|nvim)$'

_rofi_filterable_entries() {
    local entry
    while IFS= read -r entry || [[ -n "$entry" ]]; do
        printf '%s\0permanent\x1ffalse\n' "$entry"
    done
}

rofi_menu() {
    local lines="${2:-10}"
    _rofi_filterable_entries | rofi -dmenu -i -format s -auto-select \
        -theme-str "listview { columns: 1; lines: ${lines}; fixed-height: false; dynamic: true; }" \
        -p "$1"
}

open_all() {
    for url in "$@"; do
        "$BROWSER" "$url" &
    done
}

open_private() {
    local args=()
    case "$BROWSER" in
        zen-browser|librewolf|firefox) args+=(--private-window) ;;
        brave-origin|brave|chromium|google-chrome|chrome) args+=(--incognito) ;;
    esac
    [ -n "$1" ] && args+=("$1")
    "$BROWSER" "${args[@]}" &>/dev/null &
}

_add_history() {
    local history="$1" entry="$2"
    mkdir -p "$(dirname "$history")"
    { grep -Fxv -- "$entry" "$history" 2>/dev/null; printf '%s\n' "$entry"; } > "$history.tmp"
    mv "$history.tmp" "$history"
}

_refresh_cache() {
    local cache_file="$1" mtime_file="$2" get_mtime="$3" build_cache="$4"
    if [[ ! -f "$cache_file" ]] || [[ ! -f "$mtime_file" ]]; then
        "$build_cache"
        return
    fi
    [[ "$("$get_mtime")" != "$(cat "$mtime_file")" ]] && "$build_cache"
}

_manga_rofi_menu() {
    _rofi_filterable_entries | rofi -dmenu -i -no-custom -selected-row 0 -format i \
        -theme-str 'listview { columns: 1; lines: 12; fixed-height: false; dynamic: true; }' \
        -p "$1"
}

# ----- sites search -----
config_folders=(aria2 gallery-dl kitty waybar rofi hypr mpv swayimg yt-dlp swaync zathura fish fuzzel nano nvim quickshell zed)

ai_urls=(
    "https://chatgpt.com"
    "https://claude.ai"
    "https://duck.ai/"
    "https://kimi.com"
    "https://grok.com"
    "https://gemini.google.com/"
    "https://aistudio.google.com/"
    "https://chat.deepseek.com/"
    "https://chat.qwen.ai/"
)

anime_urls=(
    "https://animekai.to/home"
    "https://www.miruro.tv/"
    "https://kuudere.ru"
    "https://kaa.lt/"
)

web_urls=(
    "https://reddit.com"
    "https://letterboxd.com/yuugentsi/"
    "https://myanimelist.net"
    "https://anilist.co"
    "https://www.privacyguides.org/en/tools/"
    "https://news.ycombinator.com/"
    "https://lobste.rs/"
    "https://www.techmeme.com/"
    "https://apt.izzysoft.de/fdroid/"
    "https://f-droid.org/"
    "https://danbooru.donmai.us/"
    "https://www.deepl.com/en"
    "https://mail.google.com"
    "https://github.com"
    "https://wikipedia.org"
    "https://mail.proton.me/u/0/inbox"
    "https://pass.proton.me/u/0"
    "https://citywalks.live"
    "https://www.lofi.cafe/"
)

streaming_urls=(
    "https://www.cineby.sc/"
    "https://67movies.net"
    "https://popcornmovies.org/home"
    "https://shuttletv.su"
)

favorites_urls=(
    "https://wallhaven.cc/toplist"
    "https://youtube.com"
    "https://music.youtube.com"
    "https://last.fm"
    "https://pinterest.com"
    "https://fmhy.net/beginners-guide"
    "https://x.com"
    "https://addons.mozilla.org"
    "https://store.steampowered.com"
)

tech_urls=(
    "https://hackernoon.com/"
    "https://www.reuters.com/technology/"
    "https://www.wsj.com/tech"
    "https://www.androidpolice.com/"
    "https://techcrunch.com/"
)

open_site_choice() {
    case "$1" in
        *ChatGPT) "$BROWSER" "https://chatgpt.com" ;;
        *Claude) "$BROWSER" "https://claude.ai" ;;
        *DuckAI) "$BROWSER" "https://duck.ai/" ;;
        *Kimi) "$BROWSER" "https://kimi.com" ;;
        *Grok) "$BROWSER" "https://grok.com" ;;
        *Gemini) "$BROWSER" "https://gemini.google.com/" ;;
        *AI\ Studio) "$BROWSER" "https://aistudio.google.com/" ;;
        *DeepSeek) "$BROWSER" "https://chat.deepseek.com/" ;;
        *Qwen) "$BROWSER" "https://chat.qwen.ai/" ;;
        *AnimeKai) "$BROWSER" "https://animekai.to/home" ;;
        *Miruro) "$BROWSER" "https://www.miruro.tv/" ;;
        *Kuudere) "$BROWSER" "https://kuudere.ru" ;;
        *Kaa) "$BROWSER" "https://kaa.lt/" ;;
        *MyAnimeList) "$BROWSER" "https://myanimelist.net" ;;
        *AniList) "$BROWSER" "https://anilist.co" ;;
        *Twitter) "$BROWSER" "https://x.com" ;;
        *Reddit) "$BROWSER" "https://reddit.com" ;;
        *Letterboxd) "$BROWSER" "https://letterboxd.com/yuugentsi/" ;;
        *Pinterest) "$BROWSER" "https://pinterest.com" ;;
        *Last.fm) "$BROWSER" "https://last.fm/user/yuugentsi" ;;
        *Privacy\ Guides) "$BROWSER" "https://www.privacyguides.org/en/tools/" ;;
        *Hacker\ News) "$BROWSER" "https://news.ycombinator.com/" ;;
        *Lobsters) "$BROWSER" "https://lobste.rs/" ;;
        *Techmeme) "$BROWSER" "https://www.techmeme.com/" ;;
        *FMHY) "$BROWSER" "https://fmhy.net/beginners-guide" ;;
        *IzzyOnDroid) "$BROWSER" "https://apt.izzysoft.de/fdroid/" ;;
        *FDroid) "$BROWSER" "https://f-droid.org/" ;;
        *YouTube|*yt) "$BROWSER" "https://youtube.com" ;;
        *YouTube\ Music|*music) "$BROWSER" "https://music.youtube.com" ;;
        *Danbooru) "$BROWSER" "https://danbooru.donmai.us/" ;;
        *Wallhaven) "$BROWSER" "https://wallhaven.cc/toplist" ;;
        *DeepL) "$BROWSER" "https://www.deepl.com/en" ;;
        *Gmail) "$BROWSER" "https://mail.google.com" ;;
        *GitHub) "$BROWSER" "https://github.com/repos" ;;
        *Wikipedia) "$BROWSER" "https://wikipedia.org" ;;
        *Proton\ Mail) "$BROWSER" "https://mail.proton.me/u/0/inbox" ;;
        *Proton\ Pass) "$BROWSER" "https://pass.proton.me/u/0" ;;
        *CityWalks) "$BROWSER" "https://citywalks.live" ;;
        *Lofi\ Cafe) "$BROWSER" "https://www.lofi.cafe/" ;;
        *X.com) "$BROWSER" "https://x.com" ;;
        *Extensions) "$BROWSER" "https://addons.mozilla.org" ;;
        *Steam) "$BROWSER" "https://store.steampowered.com" ;;
        *HackerNoon) "$BROWSER" "https://hackernoon.com/" ;;
        *Reuters\ Tech) "$BROWSER" "https://www.reuters.com/technology/" ;;
        *WSJ\ Tech) "$BROWSER" "https://www.wsj.com/tech" ;;
        *Android\ Police) "$BROWSER" "https://www.androidpolice.com/" ;;
        *TechCrunch) "$BROWSER" "https://techcrunch.com/" ;;
        *Cineby) "$BROWSER" "https://www.cineby.sc/" ;;
        *67Movies) "$BROWSER" "https://67movies.net" ;;
        *PopcornMovies) "$BROWSER" "https://popcornmovies.org/home" ;;
        *ShuttleTV) "$BROWSER" "https://shuttletv.su" ;;
        *aria2) zeditor "$HOME/.config/aria2" ;;
        *gallery-dl) zeditor "$HOME/.config/gallery-dl" ;;
        *kitty) zeditor "$HOME/.config/kitty" ;;
        *waybar) zeditor "$HOME/.config/waybar" ;;
        *rofi) zeditor "$HOME/.config/rofi" ;;
        *hypr) zeditor "$HOME/.config/hypr" ;;
        *mpv) zeditor "$HOME/.config/mpv" ;;
        *swayimg) zeditor "$HOME/.config/swayimg" ;;
        *yt-dlp) zeditor "$HOME/.config/yt-dlp" ;;
        *swaync) zeditor "$HOME/.config/swaync" ;;
        *zathura) zeditor "$HOME/.config/zathura" ;;
        *fish) zeditor "$HOME/.config/fish" ;;
        *fuzzel) zeditor "$HOME/.config/fuzzel" ;;
        *nano) zeditor "$HOME/.config/nano" ;;
        *nvim) zeditor "$HOME/.config/nvim" ;;
        *quickshell) zeditor "$HOME/.config/quickshell" ;;
        *zed) zeditor "$HOME/.config/zed" ;;
    esac
}

open_query_or_home() {
    if [ -n "$1" ]; then
        "$BROWSER" "$2"
    else
        "$BROWSER" "$3"
    fi
}

download_with_notify() {
    ("$HOME/.config/hypr/scripts/quickshell.sh" notify 5 2000 "rgb(a6e3a1)" "󰄬" && "$@" && "$HOME/.config/hypr/scripts/quickshell.sh" notify 5 3000 "rgb(a6e3a1)" "󰄬") &>/dev/null &
}

set_random_wallpaper() {
    local cache="$HOME/.cache/scripts/wallpapers" wp
    mkdir -p "$cache"
    wp=$(find "$HOME/0/pictures/wallpapers" -type f \( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" -o -iname "*.webp" \) 2>/dev/null | shuf -n 1)
    [[ -z "$wp" ]] && exit 1
    if [[ "$1" == blur ]]; then
        magick "$wp" -scale 1920x1080^ -gravity center -extent 1920x1080 -blur 0x15 -modulate 60 "$cache/current"
    else
        cp -- "$wp" "$cache/current"
    fi
    printf "splash = false\nipc = true\npreload = %s\nwallpaper = ,%s,cover\n" "$cache/current" "$cache/current" > "$cache/hyprpaper.conf"
    pgrep -x hyprpaper >/dev/null || hyprpaper -c "$cache/hyprpaper.conf" &>/dev/null & sleep 0.5
    hyprctl hyprpaper preload "$cache/current" &>/dev/null
    hyprctl hyprpaper wallpaper ",$cache/current,cover" &>/dev/null
    hyprctl hyprpaper unload unused &>/dev/null
    "$HOME/.config/hypr/scripts/quickshell.sh" notify 5 2200 "rgb(cba6f7)" "$2"
}

handle_bang() {
    local input="$1"
    local bang query encoded
    bang=${input%% *}
    query=${input#* }
    [ "$bang" = "$query" ] && query=""
    encoded=$(python3 -c "import urllib.parse, sys; print(urllib.parse.quote(sys.argv[1]))" "$query" 2>/dev/null || printf '%s' "$query")

    case "$bang" in
        .youtube|.yt) open_query_or_home "$query" "https://www.youtube.com/results?search_query=$encoded" "https://youtube.com" ;;
        .x|.twitter) open_query_or_home "$query" "https://x.com/search?q=$encoded&src=typed_query" "https://x.com" ;;
        .dan|.danbooru) open_query_or_home "$query" "https://danbooru.donmai.us/posts?tags=$encoded&z=5" "https://danbooru.donmai.us" ;;
        .lastfm|.last) open_query_or_home "$query" "https://last.fm/user/$encoded" "https://last.fm/user/yuugentsi" ;;
        .walltop|.wall) "$BROWSER" "https://wallhaven.cc/toplist" ;;
        .wallhot)       "$BROWSER" "https://wallhaven.cc/hot" ;;
        .github|.git) open_query_or_home "$query" "https://github.com/$encoded" "https://github.com/yuugentsi" ;;
        .gh) open_query_or_home "$query" "https://github.com/$encoded" "https://github.com/Yuugentsi?tab=repositories" ;;
        .g) open_query_or_home "$query" "https://www.google.com/search?q=$encoded" "https://google.com" ;;
        .d|.ddg) open_query_or_home "$query" "https://duckduckgo.com/?q=$encoded" "https://duckduckgo.com" ;;
        .p) open_private "$query" ;;
        .reddit) open_query_or_home "$query" "https://www.reddit.com/search/?q=$encoded" "https://reddit.com" ;;
        .r) open_query_or_home "$query" "https://www.reddit.com/r/$encoded" "https://reddit.com" ;;
        .pin) open_query_or_home "$query" "https://www.pinterest.com/search/pins/?q=$encoded" "https://pinterest.com" ;;
        .mpv) mpv "$query" &>/dev/null & ;;
        .webm) (
            IFS= read -r -d '' video < <(find "$HOME" -type d \( -path "*/\.*" -o -name node_modules \) -prune -o -type f -iname "*.webm" -print0 2>/dev/null | shuf -z -n 1)
            [[ -n "$video" ]] || exit 0
            mpv -- "$video"
        ) &>/dev/null & ;;
        .mp4) download_with_notify yt-dlp -f "bestvideo[ext=mp4]+bestaudio[ext=m4a]/best[ext=mp4]/best" -o "$HOME/videos/yt/%(title)s.%(ext)s" "$query" ;;
        .mp3) download_with_notify yt-dlp -x --audio-format mp3 -o "$HOME/music/yt/%(title)s.%(ext)s" "$query" ;;
        .dl) download_with_notify gallery-dl "$query" ;;
        .cfg) zeditor "${config_folders[@]/#/$HOME/.config/}" &>/dev/null & ;;
        .zed)
            if [ -n "$query" ]; then
                zeditor "$HOME/$query" &>/dev/null &
            else
                zeditor "$HOME" &>/dev/null &
            fi
            ;;
        .ins) kitty -e sudo pacman -S --noconfirm "$query" &>/dev/null & ;;
        .play) (pgrep -x mpv | xargs -r kill -9 2>/dev/null; sleep 0.1; mpv --shuffle --no-video "$HOME/0/music"/**/*) &>/dev/null & ;;
        .manga) (
            MANGA_HISTORY="$HOME/.cache/scripts/manga/random_history.txt"
            mkdir -p "$(dirname "$MANGA_HISTORY")"
            all_manga=$(find "$HOME" -type d \( -path "*/\.*" -o -path "*/node_modules" -o -path "*/.cache" -o -path "*/.local" -o -path "*/.config" \) -prune -o -type f -iname "*.cbz" -print 2>/dev/null)
            [[ -z "$all_manga" ]] && exit 0
            unplayed=$(grep -Fxvf "$MANGA_HISTORY" <<< "$all_manga" 2>/dev/null)
            [[ -z "$unplayed" ]] && : > "$MANGA_HISTORY" && unplayed="$all_manga"
            manga=$(echo "$unplayed" | shuf -n 1)
            echo "$manga" >> "$MANGA_HISTORY"
            zathura "$manga" &>/dev/null &
        ) &>/dev/null & ;;
        .wallpaper|.wp) (set_random_wallpaper normal "󰄬 wallpaper set") &>/dev/null & ;;
        .wallpaperblur|.wpb) (set_random_wallpaper blur "󰄬 wallpaper set (blur)") &>/dev/null & ;;
    esac
}

run_manga_reader() {
    python3 -B "$HOME/.config/hypr/scripts/manga_reader.py"
}

if [[ -n "$1" ]]; then
    case "$1" in
        manga-reader|.manga-reader) run_manga_reader ;;
        manga|.manga) handle_bang ".manga" ;;
        .*) handle_bang "$1" ;;
        *) handle_bang ".$1" ;;
    esac
    wait
    exit 0
fi

anime_entries='❀  AnimeKai
❀  Miruro
❀  Kuudere
❀  Kaa'
anime_count=$(printf '%s\n' "$anime_entries" | wc -l)

ai_entries='❀  ChatGPT
❀  Claude
❀  DuckAI
❀  Kimi
❀  Grok
❀  Gemini
❀  AI Studio
❀  DeepSeek
❀  Qwen'
ai_count=$(printf '%s\n' "$ai_entries" | wc -l)

web_entries='❀  Reddit
❀  Letterboxd
❀  MyAnimeList
❀  AniList
❀  Privacy Guides
❀  Hacker News
❀  Lobsters
❀  Techmeme
❀  IzzyOnDroid
❀  FDroid
❀  Danbooru
❀  DeepL
❀  Gmail
❀  GitHub
❀  Wikipedia
❀  Proton Mail
❀  Proton Pass
❀  CityWalks
❀  Lofi Cafe'
web_count=$(printf '%s\n' "$web_entries" | wc -l)

streaming_entries='❀  Cineby
❀  67Movies
❀  PopcornMovies
❀  ShuttleTV'
streaming_count=$(printf '%s\n' "$streaming_entries" | wc -l)

tech_entries='❀  HackerNoon
❀  Reuters Tech
❀  WSJ Tech
❀  Android Police
❀  TechCrunch'
tech_count=$(printf '%s\n' "$tech_entries" | wc -l)

favorites_entries='❀  Wallhaven
❀  yt
❀  music
❀  Last.fm
❀  Pinterest
❀  FMHY
❀  X.com
❀  Extensions
❀  Steam'
favorites_count=$(printf '%s\n' "$favorites_entries" | wc -l)

config_entries='❀  aria2
❀  gallery-dl
❀  kitty
❀  waybar
❀  rofi
❀  hypr
❀  mpv
❀  swayimg
❀  yt-dlp
❀  swaync
❀  zathura
❀  fish
❀  fuzzel
❀  nano
❀  nvim
❀  quickshell
❀  zed'

all_entries=$(printf '%s\n%s\n%s\n%s\n%s\n%s\n%s' "$favorites_entries" "$ai_entries" "$anime_entries" "$tech_entries" "$web_entries" "$streaming_entries" "$config_entries")
all_count=$(printf '%s\n' "$all_entries" | wc -l)

websites_count=$((favorites_count + ai_count + anime_count + tech_count + web_count + streaming_count))
config_count=$(printf '%s\n' "$config_entries" | wc -l)
manga_count=0
[[ -f "$MANGA_CACHE_FILE" ]] && manga_count=$(wc -l < "$MANGA_CACHE_FILE" 2>/dev/null)
manga_count=${manga_count:-0}

run_search_all() {
    pkill -x rofi 2>/dev/null

    local all_choice
    all_choice=$(printf '%s\n' "$all_entries" | rofi_menu "❀  All:")
    [[ -z "$all_choice" ]] && exit 0

    case "$all_choice" in
        '.'*)
            handle_bang "$all_choice"
            exit 0
            ;;
        *)
            open_site_choice "$all_choice"
            ;;
    esac
}

_run_website_category() {
    local label="$1" entries="$2"
    local -n urls="$3"
    local choice
    choice=$(printf '❀  Open All\n%s' "$entries" | rofi_menu "❀  $label:")
    [[ -z "$choice" ]] && exit 0
    if [[ "$choice" == *"Open All" ]]; then
        open_all "${urls[@]}"
    else
        open_site_choice "$choice"
    fi
}

run_websites_menu() {
    pkill -x rofi 2>/dev/null

    local ws_choice
    ws_choice=$(printf '❀  Favorites (%s)\n❀  Web (%s)\n❀  Tech (%s)\n❀  AI (%s)\n❀  Anime (%s)\n❀  Streaming (%s)' \
        "$favorites_count" "$web_count" "$tech_count" "$ai_count" "$anime_count" "$streaming_count" \
        | rofi_menu "❀  Websites:" 6)
    [[ -z "$ws_choice" ]] && exit 0

    case "$ws_choice" in
        *"Favorites ("*")") _run_website_category Favorites "$favorites_entries" favorites_urls ;;
        *"Web ("*")") _run_website_category Web "$web_entries" web_urls ;;
        *"Tech ("*")") _run_website_category Tech "$tech_entries" tech_urls ;;
        *"AI ("*")") _run_website_category AI "$ai_entries" ai_urls ;;
        *"Anime ("*")") _run_website_category Anime "$anime_entries" anime_urls ;;
        *"Streaming ("*")") _run_website_category Streaming "$streaming_entries" streaming_urls ;;
    esac
}

run_config_menu() {
    pkill -x rofi 2>/dev/null

    local config_choice
    config_choice=$(printf '󰁯  Backup → dotfiles.zip\n❀  Open All\n%s' "$config_entries" | rofi_menu "❀  Cfg:" 14)
    [[ -z "$config_choice" ]] && exit 0
    if [[ "$config_choice" == *Backup* ]]; then
        cd "$HOME/.config" && zip -rq "$HOME/dotfiles.zip" "${config_folders[@]}" \
            && "$HOME/.config/hypr/scripts/quickshell.sh" notify 5 3000 "rgb(a6e3a1)" "󰁯  Backup saved → ~/dotfiles.zip" \
            || "$HOME/.config/hypr/scripts/quickshell.sh" notify 3 3000 "rgb(f38ba8)" "󰅗  Backup failed"
        exit 0
    fi
    if [[ "$config_choice" == *"Emoji Picker" ]]; then
        rofi -modi emoji -show emoji -emoji-format '{emoji}' -emoji-mode copy
        exit 0
    fi
    if [[ "$config_choice" == *"Open All" ]]; then
        zeditor "${config_folders[@]/#/$HOME/.config/}" &>/dev/null &
        exit 0
    fi
    local cfg
    cfg=$(echo "$config_choice" | sed 's/^❀  //')
    zeditor "$HOME/.config/$cfg" &
}

# ----- manga -----
_manga_find() {
    if command -v fd &>/dev/null; then
        fd -e cbz --exclude .cache --exclude .local --exclude .config --exclude node_modules --exclude '.*' --base-directory "$MANGA_DIR" 2>/dev/null
    else
        find "$MANGA_DIR" -type d \( -path "*/\.*" -o -path "*/node_modules" -o -path "*/.cache" -o -path "*/.local" -o -path "*/.config" \) -prune -o -type f -iname "*.cbz" -print 2>/dev/null | sed "s|^$HOME/||"
    fi
}

_manga_size() {
    du -h "$1" 2>/dev/null | awk '{print $1}'
}

_manga_pages() {
    zipinfo -1 "$1" 2>/dev/null | grep -iE '\.(jpg|jpeg|png|webp|gif|bmp)$' | wc -l
}

_manga_get_mtime() {
    if command -v fd &>/dev/null; then
        fd -e cbz --exclude .cache --exclude .local --exclude .config --exclude node_modules --exclude '.*' -x stat --printf='%Y %s %n\n' . "$MANGA_DIR" 2>/dev/null | sort | md5sum
    else
        find "$MANGA_DIR" -type d \( -path "*/\.*" -o -path "*/node_modules" -o -path "*/.cache" -o -path "*/.local" -o -path "*/.config" \) -prune -o -type f -iname "*.cbz" -printf '%T@ %s %p\n' 2>/dev/null | sort | md5sum
    fi
}

_manga_build_cache() {
    local tmp
    tmp=$(mktemp)
    mkdir -p "$MANGA_CACHE_DIR"
    local old_cache="$MANGA_CACHE_FILE"
    while IFS= read -r path; do
        [[ -z "$path" ]] && continue
        local cached_line=""
        if [[ -f "$old_cache" ]]; then
            cached_line=$(grep -F "$path	" "$old_cache" 2>/dev/null | head -1)
        fi
        if [[ -n "$cached_line" ]]; then
            printf '%s\n' "$cached_line" >> "$tmp"
        else
            local size pages
            size=$(_manga_size "$HOME/$path")
            pages=$(_manga_pages "$HOME/$path")
            printf '%s\t%s\t%s\n' "$path" "$size" "$pages" >> "$tmp"
        fi
    done < <(_manga_find)
    mv "$tmp" "$MANGA_CACHE_FILE"
    _manga_get_mtime > "$MANGA_CACHE_MTIME"
}

_manga_sort() {
    local all hist
    all=$(mktemp)
    hist=$(mktemp)
    cut -f1 "$MANGA_CACHE_FILE" | sort > "$all"
    if [[ -f "$MANGA_HISTORY" ]]; then
        cat "$MANGA_HISTORY" > "$hist"
        grep -Fxv -f "$hist" "$all" | sort
        grep -Fx -f "$all" "$hist"
    else
        cat "$all"
    fi
    rm -f "$all" "$hist"
}

run_manga_menu() {
    pkill -x rofi 2>/dev/null
    _refresh_cache "$MANGA_CACHE_FILE" "$MANGA_CACHE_MTIME" _manga_get_mtime _manga_build_cache
    [[ ! -f "$MANGA_CACHE_FILE" ]] && exit 0

    declare -a MANGA_PATHS MANGA_LABELS

    LAST_READ=$(tail -n 1 "$MANGA_HISTORY" 2>/dev/null)
    [[ -n "$LAST_READ" ]] && MANGA_PATHS+=("$LAST_READ") && MANGA_LABELS+=("➜ last")

    while IFS= read -r path; do
        [[ -z "$path" ]] && continue
        local info size pages
        info=$(grep -F "$path" "$MANGA_CACHE_FILE" | head -1)
        [[ -z "$info" ]] && continue
        size=$(printf '%s' "$info" | cut -f2)
        pages=$(printf '%s' "$info" | cut -f3)
        MANGA_PATHS+=("$path")
        MANGA_LABELS+=("$(printf '%-7s %-4s %s' "$size" "$pages" "$path")")
    done < <(_manga_sort)

    [[ ${#MANGA_PATHS[@]} -eq 0 ]] && exit 0

    idx=$(printf '%s\n' "${MANGA_LABELS[@]}" | _manga_rofi_menu "manga")
    [[ -z "$idx" ]] && exit 0

    choice="${MANGA_PATHS[$idx]}"
    [[ -z "$choice" ]] && exit 0

    file="$HOME/$choice"
    [[ -f "$file" ]] || exit 0

    [[ "${MANGA_LABELS[$idx]}" == "➜ last" ]] || _add_history "$MANGA_HISTORY" "$choice"
    zathura "$file" >/dev/null 2>&1 &
}

# ----- media.py -----
run_video_menu() { python3 -B "$HOME/.config/hypr/scripts/media.py" video; }
run_image_menu() { python3 -B "$HOME/.config/hypr/scripts/media.py" image "$HOME/0/pictures"; }

# ----- files -----
_files_get_mtime() {
    find "$HOME" -maxdepth 2 -type d ! -path "*/.local" ! -path "*/.cache" -printf '%T@ %p\n' 2>/dev/null | sort | md5sum
}

_files_build_cache() {
    local tmp
    tmp=$(mktemp)
    mkdir -p "$FILES_CACHE_DIR"

    find "$HOME" -type d \( -path "*/\.*" -o -path "*/node_modules" -o -path "*/.cache" -o -path "*/.local" -o -path "*/.config" -o -path "*/target" -o -path "*/build" -o -path "*/dist" \) -prune -o -type d -print 2>/dev/null | sed "s|$HOME/||" | head -n $FILES_LIMIT | \
        while IFS= read -r line; do
            [[ -n "$line" ]] && printf 'dir\t%s\n' "$line"
        done >> "$tmp"

    find "$HOME" -type d \( -path "*/\.*" -o -path "*/node_modules" -o -path "*/.cache" -o -path "*/.local" -o -path "*/.config" -o -path "*/target" -o -path "*/build" -o -path "*/dist" \) -prune -o -type f -print 2>/dev/null | sed "s|$HOME/||" | head -n $FILES_LIMIT | \
        while IFS= read -r line; do
            [[ -n "$line" ]] && printf 'file\t%s\n' "$line"
        done >> "$tmp"

    mv "$tmp" "$FILES_CACHE_FILE"
    _files_get_mtime > "$FILES_CACHE_MTIME"
}

_files_get_count() {
    local type="$1"
    awk -F'\t' '$1 == "'"$type"'" {count++} END {print count+0}' "$FILES_CACHE_FILE" 2>/dev/null
}

_files_get_text_count() {
    grep -E "$TEXT_FILE_PATTERN" "$FILES_CACHE_FILE" | wc -l
}

_files_get_config_count() {
    local dirs=(aria2 gallery-dl kitty rofi swayimg mpv swaync fish yt-dlp zathura hypr waybar)
    local count=0
    for d in "${dirs[@]}"; do
        [[ -d "$HOME/.config/$d" ]] && ((count++))
        if [[ -d "$HOME/.config/$d" ]]; then
            count=$((count + $(find "$HOME/.config/$d" -type f 2>/dev/null | wc -l)))
        fi
    done
    echo "$count"
}

_files_open_in_editor() {
    if command -v nvim &>/dev/null; then
        nohup nvim "$1" >/dev/null 2>&1 &
    else
        nohup zeditor "$1" >/dev/null 2>&1 &
    fi
}

run_files_menu() {
    pkill -x rofi 2>/dev/null
    _refresh_cache "$FILES_CACHE_FILE" "$FILES_CACHE_MTIME" _files_get_mtime _files_build_cache

    local file_count=$(_files_get_count file)
    local dir_count=$(_files_get_count dir)
    local text_count=$(_files_get_text_count)
    local config_count=$(_files_get_config_count)

    local LAST_READ=$(tail -n 1 "$FILES_HISTORY" 2>/dev/null | grep -v '^$')
    local menu_entries=""
    [[ -n "$LAST_READ" ]] && menu_entries+="➜  last\n"
    menu_entries+="󰉋  All Folders ($dir_count)\n󰈙  All Files ($file_count)\n󰈙  Text Files ($text_count)\n󰒓  Cfg Files ($config_count)\n󰈙  Other Files"

    local chosen=$(printf '%b' "$menu_entries" | _manga_rofi_menu "❀  fd:" 6)
    [ -z "$chosen" ] && exit 0

    local file=""

    if [[ "$chosen" == "➜  last" ]]; then
        file="$LAST_READ"
        local fullpath="$HOME/$file"
        if [ -f "$fullpath" ] || [ -d "$fullpath" ]; then
            _files_open_in_editor "$fullpath"
        else
            "$HOME/.config/hypr/scripts/quickshell.sh" notify -1 2000 0 "fontsize:16 󰅙 last not found"
        fi
        exit 0
    fi

    if [[ "$chosen" == *"All Folders"* ]]; then
        file=$(grep $'^dir\t' "$FILES_CACHE_FILE" | cut -f2 | sed 's/^/󰉋  /' | _manga_rofi_menu "󰉋  Folders:")
        file="${file#󰉋  }"

    elif [[ "$chosen" == *"All Files"* ]]; then
        file=$(grep $'^file\t' "$FILES_CACHE_FILE" | cut -f2 | sed 's/^/󰈙  /' | _manga_rofi_menu "󰈙  Files:")
        file="${file#󰈙  }"

    elif [[ "$chosen" == *"Text Files"* ]]; then
        file=$(grep -E "$TEXT_FILE_PATTERN" "$FILES_CACHE_FILE" | cut -f2 | sed 's/^/󰈙  /' | _manga_rofi_menu "󰈙  Text:")
        file="${file#󰈙  }"

    elif [[ "$chosen" == *"Cfg Files"* ]]; then
        local config_dirs=(aria2 gallery-dl kitty rofi swayimg mpv swaync fish yt-dlp zathura hypr waybar fuzzel nano nvim quickshell zed)
        local config_entries="󰒓  Open All\n"
        for d in "${config_dirs[@]}"; do
            if [[ -d "$HOME/.config/$d" ]]; then
                config_entries+="󰉋  $d\n"
                while IFS= read -r f; do
                    local rel=$(echo "$f" | sed "s|$HOME/.config/$d/||")
                    config_entries+="󰈙  $d/$rel\n"
                done < <(find "$HOME/.config/$d" -type f 2>/dev/null | sort)
            fi
        done
        file=$(printf '%b' "$config_entries" | _manga_rofi_menu "󰒓  Cfg:")
        [[ "$file" == "󰒓  Open All" ]] && {
            zeditor "${config_folders[@]/#/$HOME/.config/}" &>/dev/null &
            exit 0
        }
        file="${file#󰉋  }"
        file="${file#󰈙  }"
        [[ -n "$file" ]] && file=".config/$file"

    else
        file=$(grep -Ev "$TEXT_FILE_PATTERN" "$FILES_CACHE_FILE" | cut -f2 | sed 's/^/󰈙  /' | _manga_rofi_menu "󰈙  Other:")
        file="${file#󰈙  }"
    fi

    [ -z "$file" ] && exit 0

    local fullpath="$HOME/$file"

    if [ -d "$fullpath" ]; then
        _files_open_in_editor "$fullpath"
        _add_history "$FILES_HISTORY" "$file"
    elif [ -f "$fullpath" ]; then
        if [[ $'file\t'"$fullpath" =~ $TEXT_FILE_PATTERN ]]; then
            nvim "$fullpath" &>/dev/null &
        else case "$fullpath" in
            *.cbz|*.cbr|*.pdf)
                zathura "$fullpath" &>/dev/null &
                ;;
            *.mp4|*.mp3|*.mkv|*.webm|*.avi|*.mov|*.flv|*.m4a|*.ogg|*.flac|*.wav|*.aac|*.opus|*.wma)
                mpv "$fullpath" &>/dev/null &
                ;;
            *)
                xdg-open "$fullpath" &>/dev/null &
                ;;
        esac; fi
        _add_history "$FILES_HISTORY" "$file"
    else
        "$HOME/.config/hypr/scripts/quickshell.sh" notify -1 2000 0 "fontsize:16 󰅙 not found"
    fi
}

run_power_menu() {
    case "$(printf '❀  Shutdown\n❀  Reboot\n❀  Logout' | rofi_menu "❀  Power:" 3)" in
        *Shutdown) systemctl poweroff ;;
        *Reboot) systemctl reboot ;;
        *Logout) hyprctl dispatch exit 2>/dev/null || loginctl terminate-user "$USER" ;;
    esac
}

main_menu_items=()
main_menu_items+=('❀  Search All ('"$all_count"')')
main_menu_items+=('❀  Websites ('"$websites_count"')')
main_menu_items+=('❀  Cfg ('"$config_count"')')
[[ "$manga_count" -gt 0 ]] && main_menu_items+=('❀  Mangas ('"$manga_count"')')
main_menu_items+=('❀  Manga Reader')
main_menu_items+=('❀  Videos')
main_menu_items+=('❀  Images')
main_menu_items+=('❀  Files')
main_menu_items+=('❀  Power')
chosen=$(printf '%s\n' "${main_menu_items[@]}" | rofi_menu "❀  tr:" "${#main_menu_items[@]}")
case "$chosen" in
    '.'*)  handle_bang "$chosen" ;;
    *Search*) run_search_all ;;
    *Websites*) run_websites_menu ;;
    *Cfg*) run_config_menu ;;
    *Manga\ Reader*) run_manga_reader ;;
    *Mangas*) run_manga_menu ;;
    *Videos*) run_video_menu ;;
    *Images*) run_image_menu ;;
    *Files*)  run_files_menu ;;
    *Power*)  run_power_menu ;;
esac

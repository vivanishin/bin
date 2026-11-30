#!/bin/bash

die()
{
    [ $# -gt 0 ] && echo >&2 "$@"
    exit 1
}

maybe_add_proxy()
{
    local url=$1
    case "$url" in
        https://youtube.com*|https://www.youtube.com*|https://youtu.be*)
            printf "%s\n" "${proxy[@]}"
            ;;
        *)
            :
            ;;
    esac
    echo "$url"
}

cmd=(yt-dlp --cookies-from-browser chromium:~/.local/share/qutebrowser)
plugin_dir=~/.priv/yt-dlp-plugins
if [ -d "$plugin_dir" ]; then
    cmd+=(--plugin-dirs "$plugin_dir")
fi
proxy=(--proxy socks://127.0.0.1:1080)

output_template='%(alt_title,title)s [%(id)s].%(ext)s'
output_set=false
ignore_output=true
while [ $# -gt 0 ]; do
    case "$1" in
        --sport|-s|--playlist)
            output_template='%(playlist_index)s:%(alt_title,title)s.%(ext)s'
            ;;
        --proxy|-p)
            cmd+=("${proxy[@]}")
            ;;
        -v|--verbose)
            ignore_output=false
            set -x
            ;;
        --quality)
            cmd+=(-f)
            case "$2" in
                auto)
                    cmd+=(bestvideo.2+bestaudio)
                    ;;
                *)
                    cmd+=("$2")
                    ;;
            esac
            shift
            ;;
        --use-extractors)
            cmd+=("$1" "$2")
            shift
            ;;
        --output)
            cmd+=("$1" "$2")
            output_set=true
            shift
            ;;
        -*)
            cmd+=($1)
            ;;
        *)
            [ $# -eq 1 ] || die "extra arguments:" "$@"
            readarray -t -O "${#cmd[@]}" cmd < <(maybe_add_proxy "$1")
            ;;
    esac
    shift
done

$output_set || cmd+=(-o "$output_template")

if $ignore_output; then
   "${cmd[@]}" &>/dev/null
else
   "${cmd[@]}"
fi


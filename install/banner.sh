#!/usr/bin/env bash
source "$GROOB_DIR/install/core.sh"

BAR_WIDTH=${BAR_WIDTH:-80}        # total width of ═ bars
BAR_DELAY=${BAR_DELAY:-0.006}     # delay per bar step

ART_DELAY=${ART_DELAY:-0.02}      # delay per reveal frame
ART_STEP=${ART_STEP:-1}           # columns revealed per side per frame
EDGE_STYLE=${EDGE_STYLE:-'1;97'}  # SGR style of the leading edges

WAVE_LOOPS=${WAVE_LOOPS:-1}       # times the gradient cycles
WAVE_DELAY=${WAVE_DELAY:-0.02}    # delay per wave frame

GRADIENT=(196 197 198 199 200 201 165 129 93 57 63 69 75 81 87 51 45 39 33 27)

mapfile -t ART <<'EOF'

	       █████████                              █████
	      ███░░░░░███                            ░░███
	     ███     ░░░  ████████   ██████   ██████  ░███████
	    ░███         ░░███░░███ ███░░███ ███░░███ ░███░░███
	    ░███    █████ ░███ ░░░ ░███ ░███░███ ░███ ░███ ░███
	    ░░███  ░░███  ░███     ░███ ░███░███ ░███ ░███ ░███
	     ░░█████████  █████    ░░██████ ░░██████  ████████
	      ░░░░░░░░░  ░░░░░      ░░░░░░   ░░░░░░  ░░░░░░░░



	     █████                     █████              ████  ████
	    ░░███                     ░░███              ░░███ ░░███
	     ░███  ████████    █████  ███████    ██████   ░███  ░███
	     ░███ ░░███░░███  ███░░  ░░░███░    ░░░░░███  ░███  ░███
	     ░███  ░███ ░███ ░░█████   ░███      ███████  ░███  ░███
	     ░███  ░███ ░███  ░░░░███  ░███ ███ ███░░███  ░███  ░███
	     █████ ████ █████ ██████   ░░█████ ░░████████ █████ █████
	    ░░░░░ ░░░░ ░░░░░ ░░░░░░     ░░░░░   ░░░░░░░░ ░░░░░ ░░░░░

EOF

animate_bar() {
    local half=$((BAR_WIDTH / 2)) i
    echo -ne "$BLUE"
    for ((i = 0; i < half; i++)); do
        printf '\e[%dG═\e[%dG═' $((half - i)) $((half + i + 1))
        sleep "$BAR_DELAY"
    done
    echo -e "$NC"
}

render_frame() {
    local col=$1 width=$2 i line color gap
    tput rc
    for i in "${!ART[@]}"; do
        printf -v line '%-*s' "$width" "${ART[i]}"
        color=${GRADIENT[i % ${#GRADIENT[@]}]}
        gap=$((width - 2 * col))

        if (( gap <= 0 )); then
            printf '\e[38;5;%sm%s\e[0m\e[K\n' "$color" "$line"
        else
            printf '\e[38;5;%sm%s\e[%sm%s\e[0m%*s\e[%sm%s\e[0;38;5;%sm%s\e[0m\e[K\n' \
                "$color" "${line:0:col}" \
                "$EDGE_STYLE" "${line:col:1}" \
                $((gap > 2 ? gap - 2 : 0)) '' \
                "$EDGE_STYLE" "${line:width-col-1:1}" \
                "$color" "${line:width-col}"
        fi
    done
}

animate_art() {
    local width=0 col line half
    for line in "${ART[@]}"; do
        (( ${#line} > width )) && width=${#line}
    done
    half=$(((width + 1) / 2))

    tput sc
    for ((col = 0; col < half; col += ART_STEP)); do
        render_frame "$col" "$width"
        sleep "$ART_DELAY"
    done
    render_frame "$half" "$width"   # always finish fully drawn
}

color_wave() {
    local n=${#GRADIENT[@]} total off i
    total=$((n * WAVE_LOOPS))

    for ((off = 1; off <= total; off++)); do
        tput rc
        for i in "${!ART[@]}"; do
            printf '\e[0;38;5;%sm%s\e[0m\e[K\n' \
                "${GRADIENT[(i - off % n + n) % n]}" "${ART[i]}"
        done
        sleep "$WAVE_DELAY"
    done
}

show_banner() {
    clear
    tput civis
    trap 'tput cnorm' EXIT

    animate_bar
    echo
    animate_art
    color_wave
    echo
    animate_bar
    echo
    echo

    tput cnorm
}

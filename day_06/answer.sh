#! /usr/bin/env bash

declare -A lengths
declare -A links
length=0

abs() { echo $(( $1 < 0 ? -$1 : $1 )); }
dist() { echo $(( $(abs $(($1 - $3))) + $(abs $(($2 - $4))) )); }

while IFS= read -r line || [[ -n "$line" ]]; do
    IFS=- read from target <<< "${line}"
    IFS=',' read -ra values <<< "${target}"

    for to in "${values[@]}"; do
        links[${from},${lengths[$from]:-0}]=${to}
        (( lengths[$from]++ ))

        links[${to},${lengths[$to]:-0}]=${from}
        (( lengths[$to]++ ))
    done
done < ${1:-example}

declare -A removed
declare -A remainings
for light in "${!lengths[@]}"; do
    remainings["$light"]="${lengths[$light]}"
done

while (( ${#remainings[@]} != 1 )); do
    border=()
    for light in "${!remainings[@]}"; do
        if [[ "${remainings[$light]}" -lt 4 ]]; then
            border+=("${light}")
        fi
    done

    for light in "${border[@]}"; do
        for (( i=0; i<lengths[$light]; i++ )); do
            n="${links[${light},${i}]}"
            if [[ ! -v removed[$n] ]]; then
                (( remainings[$n]-- ))
            fi
        done
        removed[${light}]=1
        unset remainings[${light}]
    done
done

for light in "${!remainings[@]}"; do
    echo "Part 1: ${light}"
done

declare -A distance_from_p1=([1]=0)
to_visit=(1)

while (( ${#to_visit[@]} > 0 )); do
    current="${to_visit[0]}"
    to_visit=("${to_visit[@]:1}")

    for (( i=0; i<lengths[$current]; i++ )); do
        n="${links[${current},${i}]}"
        if [[ ! -v distance_from_p1[$n] ]]; then
            distance_from_p1[$n]=$(( distance_from_p1[$current] + 1 ))
            to_visit+=("$n")
        fi
    done
done

declare -A distance_from_p2=([2]=0)
to_visit=(2)

while (( ${#to_visit[@]} > 0 )); do
    current="${to_visit[0]}"
    to_visit=("${to_visit[@]:1}")

    for (( i=0; i<lengths[$current]; i++ )); do
        n="${links[${current},${i}]}"
        if [[ ! -v distance_from_p2[$n] ]]; then
            distance_from_p2[$n]=$(( distance_from_p2[$current] + 1 ))
            to_visit+=("$n")
        fi
    done
done

declare -A distance_from_p3=([3]=0)
to_visit=(3)

while (( ${#to_visit[@]} > 0 )); do
    current="${to_visit[0]}"
    to_visit=("${to_visit[@]:1}")

    for (( i=0; i<lengths[$current]; i++ )); do
        n="${links[${current},${i}]}"
        if [[ ! -v distance_from_p3[$n] ]]; then
            distance_from_p3[$n]=$(( distance_from_p3[$current] + 1 ))
            to_visit+=("$n")
        fi
    done
done

corners=()
for light in "${!lengths[@]}"; do
    if [[ "${lengths[${light}]}" -eq 2 ]]; then
        corners+=($light)
    fi
done

for bottom_left in "${corners[@]}"; do
    dp1="${distance_from_p1[$bottom_left]}"
    for (( dx=-dp1; dx<=0; dx++)); do
        dy=$(( - dp1 - dx ))
        blx=$(( 47 + dx ))
        bly=$(( 30 + dy ))

        dp2=$(dist 29 59 $blx $bly)
        dp3=$(dist 56 35 $blx $bly)

        if [[ "${distance_from_p2[$bottom_left]}" -eq "${dp2}" &&
              "${distance_from_p3[$bottom_left]}" -eq "${dp3}" ]]; then

            brx=$(( blx + 40 ))
            bry=$bly
            for bottom_right in "${corners[@]}"; do
                br_dp1=$(dist $brx $bry 47 30)
                br_dp2=$(dist $brx $bry 29 59)
                br_dp3=$(dist $brx $bry 56 35)

                if [[ "${distance_from_p1[$bottom_right]}" -eq "${br_dp1}" &&
                      "${distance_from_p2[$bottom_right]}" -eq "${br_dp2}" &&
                      "${distance_from_p3[$bottom_right]}" -eq "${br_dp3}" ]]; then

                    break 3
                fi
            done
        fi
    done
done


declare -A distance_from_bl=(["${bottom_left}"]=0)
to_visit=("${bottom_left}")

while (( ${#to_visit[@]} > 0 )); do
    current="${to_visit[0]}"
    to_visit=("${to_visit[@]:1}")

    for (( i=0; i<lengths[$current]; i++ )); do
        n="${links[${current},${i}]}"
        if [[ ! -v distance_from_bl[$n] ]]; then
            distance_from_bl[$n]=$(( distance_from_bl[$current] + 1 ))
            to_visit+=("$n")
        fi
    done
done

declare -A distance_from_br=(["${bottom_right}"]=0)
to_visit=("${bottom_right}")

while (( ${#to_visit[@]} > 0 )); do
    current="${to_visit[0]}"
    to_visit=("${to_visit[@]:1}")

    for (( i=0; i<lengths[$current]; i++ )); do
        n="${links[${current},${i}]}"
        if [[ ! -v distance_from_br[$n] ]]; then
            distance_from_br[$n]=$(( distance_from_br[$current] + 1 ))
            to_visit+=("$n")
        fi
    done
done

for (( dx=0; dx <= distance_from_bl[2026]; dx++)); do
    dy=$(( distance_from_bl[2026] - dx ))
    x=$(( blx + dx ))
    y=$(( bly + dy ))
    d=$(dist $x $y $brx $bry)

    if [[ "$d" -eq "distance_from_br[2026]" ]]; then
        echo "Part 2: ${x},${y}"
    fi
done

#!/usr/bin/env bash
# Копирует util/, expense/, clients/ и net/ этого репозитория в <сервис>/third_party/wallet-common/ —
# так же, как там лежат httplib.h и nlohmann: каждый сервис собирается из
# своего репозитория без внешних зависимостей (Containerfile, CI не меняются).
#
#   bash wallet-common/scripts/vendor.sh                  # во все сервисы-соседи
#   bash wallet-common/scripts/vendor.sh ../wallet-api    # в указанные
#   bash wallet-common/scripts/vendor.sh --check [...]    # только сверить, exit 1 при расхождении
#
# Сервис-сосед — папка рядом с wallet-common, у которой уже есть
# third_party/wallet-common/ (первый раз — указать путь явно).
# Копию в сервисе руками не править: правка — здесь, потом vendor.sh.
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
check=0
if [[ "${1:-}" == "--check" ]]; then
    check=1
    shift
fi

targets=("$@")
if [[ ${#targets[@]} -eq 0 ]]; then
    for d in "$root"/../*/; do
        [[ -d "$d/third_party/wallet-common" ]] && targets+=("$d")
    done
fi
if [[ ${#targets[@]} -eq 0 ]]; then
    echo "нет сервисов с third_party/wallet-common — укажите путь явно" >&2
    exit 2
fi

version="$(tr -d '[:space:]' < "$root/VERSION")"
dirs=(util expense clients net) # что раскладывается по сервисам
commit="$(git -C "$root" describe --tags --always --dirty --abbrev=8 2>/dev/null || echo unknown)"

status=0
for t in "${targets[@]}"; do
    t="$(cd "$t" && pwd)"
    dest="$t/third_party/wallet-common"
    name="$(basename "$t")"
    if [[ $check -eq 1 ]]; then
        same=1
        for d in "${dirs[@]}"; do
            diff -r -q "$root/$d" "$dest/$d" > /dev/null 2>&1 || same=0
        done
        if [[ $same -eq 1 ]]; then
            echo "ok       $name"
        else
            echo "differs  $name"
            status=1
        fi
        continue
    fi
    mkdir -p "$dest"
    for d in "${dirs[@]}"; do
        rm -rf "${dest:?}/$d"
        cp -r "$root/$d" "$dest/$d"
    done
    printf 'wallet-common %s (%s)\nНе править: источник — репозиторий wallet-common, обновление — scripts/vendor.sh.\n' \
        "$version" "$commit" > "$dest/VENDORED"
    echo "vendored $name <- $version ($commit)"
done

# httplib.h у всех сервисов один и тот же: gateway и сервис за ним должны разбирать
# запрос одинаково (#12). Источника здесь нет, поэтому сверяются копии между собой.
if [[ $check -eq 1 ]]; then
    list=""
    for t in "${targets[@]}"; do
        h="$t/third_party/httplib.h"
        [[ -f "$h" ]] || continue
        list+="$(sha256sum < "$h" | cut -c1-12) $(sed -n 's/^#define CPPHTTPLIB_VERSION "\(.*\)"/\1/p' "$h") $(basename "$(cd "$t" && pwd)")"$'\n'
    done
    if [[ "$(cut -d' ' -f1 <<< "$list" | sort -u | grep -c .)" -gt 1 ]]; then
        echo "differs  httplib.h:"
        sed '/^$/d; s/^/  /' <<< "$list"
        status=1
    elif [[ -n "$list" ]]; then
        echo "ok       httplib.h $(head -n 1 <<< "$list" | cut -d' ' -f2)"
    fi
fi
exit $status

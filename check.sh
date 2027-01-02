if [[ "$#" -ne 1 ]]; then
    echo "Usage: bash check.sh <path>" >&2
    exit 2
fi
if [[ -r "$1" ]]; then
    echo "Файл доступен для чтения"
    exit 0
else
    echo "Файл недоступен для чтения" >&2
    exit 1
fi

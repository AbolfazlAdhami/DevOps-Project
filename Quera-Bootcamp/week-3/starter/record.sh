# record.sh: keep commands.txt for a week 3 submission.
#
#   cd ~/week3-submissions/a          (the folder of the exercise)
#   source ~/qbc14-week03/record.sh   (once per terminal; the path of this file in your starter)
#   record sudo bash ./deploy.sh v1.1.0
#   record sudo ~/qbc14-week03/labctl inspect-current a
#
# Every call appends one block to commands.txt in the folder you were in when you sourced this file:
# a line "$ COMMAND", the output of the command (stdout and stderr together), and "exit=N" with its
# exit code. A single quoted argument runs as a bash command line, so pipes and ; work inside it.
# The command's own exit code is returned, and nothing else in your shell changes.

# Sourcing again in another exercise must never append to the previous transcript.
RECORD_FILE="$PWD/commands.txt"

record() {
    local line status word
    if [ "$#" -eq 0 ]; then
        echo "usage: record COMMAND [ARG...]   or   record 'COMMAND LINE'" >&2
        return 2
    fi
    if [ "$#" -eq 1 ]; then
        line=$1
    else
        line=
        for word in "$@"; do
            case $word in
                *[[:space:]\'\"\$\`\\\|\&\;\<\>\(\)\*\?]*) word="'${word//\'/\'\\\'\'}'" ;;
            esac
            line="${line:+$line }$word"
        done
    fi
    printf '$ %s\n' "$line" >> "$RECORD_FILE"
    if [ "$#" -eq 1 ]; then
        bash -c "$1" 2>&1 | tee -a "$RECORD_FILE"
    else
        "$@" 2>&1 | tee -a "$RECORD_FILE"
    fi
    status=${PIPESTATUS[0]}
    printf 'exit=%d\n\n' "$status" >> "$RECORD_FILE"
    return "$status"
}

echo "record: commands go to $RECORD_FILE" >&2

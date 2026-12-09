# Уникальный путь в оперативной памяти
export _MEM_LOG="${_MEM_LOG:-/dev/shm/bash_log_$$}"

export -f __jetbrains_intellij_command_precmd 2>/dev/null

_SELF_PATH="$(realpath "${BASH_SOURCE[0]}")" 
_PERL_PATH="$(realpath "$(dirname "${BASH_SOURCE[0]}")/pty_logger.pl")"


# Если мы еще не внутри псевдотерминала-перехватчика — запускаем его
if [ -z "$BASH_LOGGED" ]; then
    export BASH_LOGGED=1
    
    trap 'rm -f "$_MEM_LOG" "${_MEM_LOG}.tmp"' EXIT HUP INT TERM

    # Определяем полный путь к текущему скрипту, чтобы передать его в --rcfile
    _SELF_PATH="$(realpath "${BASH_SOURCE[0]}")"
    
    # Запускаем интерактивный bash внутри PTY с встроенным перехватчиком на Perl
    script -q -f -c "bash --rcfile '$_SELF_PATH'" >(perl "$_PERL_PATH" "$_MEM_LOG")
    exit
fi


# Подгружаем ваш обычный .bashrc (алиасы, цвета, настройки)
[ -f ~/.bashrc ] && source ~/.bashrc

# активируем виртуальное окружение, если есть
[ -d .venv ] && source .venv/bin/activate

_LOG_CYCLE_IDX=0
_LOG_LAST_LEN=0

_reset_log_cycle() {
    _LOG_LAST_LEN=0
    _LOG_CYCLE_IDX=0
}
PROMPT_COMMAND="${PROMPT_COMMAND:+$PROMPT_COMMAND; }_reset_log_cycle"

_cycle_log_lines() {
    local -a lines
    mapfile -t lines < <(grep -v '^[[:space:]]*$' "$_MEM_LOG" 2>/dev/null | sed 's/\x1b\[[0-9;]*[a-zA-Z]//g')

    local count=${#lines[@]}
    [ "$count" -eq 0 ] && return

    if [ "$_LOG_LAST_LEN" -gt 0 ] && [ "$READLINE_POINT" -ge "$_LOG_LAST_LEN" ]; then
        local start_pos=$(( READLINE_POINT - _LOG_LAST_LEN ))
        READLINE_LINE="${READLINE_LINE:0:$start_pos}${READLINE_LINE:$READLINE_POINT}"
        READLINE_POINT=$start_pos
    else
        _LOG_CYCLE_IDX=0
    fi

    local target_idx=$(( count - 1 - (_LOG_CYCLE_IDX % count) ))
    local selected="${lines[$target_idx]}"

    READLINE_LINE="${READLINE_LINE:0:$READLINE_POINT}${selected}${READLINE_LINE:$READLINE_POINT}"
    READLINE_POINT=$(( READLINE_POINT + ${#selected} ))

    _LOG_LAST_LEN=${#selected}
    (( _LOG_CYCLE_IDX++ ))
}

bind -x '"\e[1;3A": _cycle_log_lines'
bind -x '"\e\e[A": _cycle_log_lines'
bind -x '"\e\eOA": _cycle_log_lines'


GREEN='\033[1;32m'
NC='\033[0m'

printf "${GREEN}#########################\n"
printf "### Grabline Started! ###\n"
printf "#########################${NC}\n"

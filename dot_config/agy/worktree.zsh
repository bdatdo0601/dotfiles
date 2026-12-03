# Isolate CLI `fleet session` launches from primary git checkouts into ~/worktrees/<repo>/<NAME>.
# - Sets FLEET_SESSION_WORKTREE=1 for native support in fleet (applies to CLI backends: Rex/tmux).
# - Also wraps `fleet session agy --rex|--tmux` so worktree routing works before fleet updates
#   and supports optional FLEET_AGY_AUTO_SETUP=1 (`bin/setup-workspace.sh --if-needed`).
# - Leaves Antigravity desktop app mode (without --rex/--tmux) untouched so project binding stays intact.
# Opt out for one call with `--no-worktree` or `FLEET_AGY_NO_WORKTREE=1`.

export FLEET_SESSION_WORKTREE="${FLEET_SESSION_WORKTREE:-1}"

fleet() {
  if [[ "${FLEET_AGY_NO_WORKTREE:-0}" != "1" \
        && "${1:-}" == "session" \
        && ( "${2:-}" == "agy" || "${2:-}" == "antigravity" ) \
        && ( "${3:-}" == "start" || "${3:-}" == "start-attach" || "${3:-}" == "start-task" ) ]]; then
    local subcmd="$3"
    local -a args=("${@:4}")
    local -a fleet_flags=()
    local -a positional=()
    local has_cli_backend=0
    local has_no_worktree=0
    local i=1
    while (( i <= ${#args[@]} )); do
      local arg="${args[$i]}"
      case "$arg" in
        --rex|--tmux)
          has_cli_backend=1
          fleet_flags+=("$arg")
          (( i++ ))
          ;;
        --no-worktree)
          has_no_worktree=1
          fleet_flags+=("$arg")
          (( i++ ))
          ;;
        --worktree)
          # Pass straight through to fleet's native --worktree handling.
          command fleet "$@"
          return $?
          ;;
        --model|--policy)
          if (( i + 1 <= ${#args[@]} )); then
            fleet_flags+=("$arg" "${args[$((i + 1))]}")
            (( i += 2 ))
          else
            command fleet "$@"
            return $?
          fi
          ;;
        --model=*|--policy=*)
          fleet_flags+=("$arg")
          (( i++ ))
          ;;
        -h|--help)
          command fleet "$@"
          return $?
          ;;
        --)
          (( i++ ))
          while (( i <= ${#args[@]} )); do
            positional+=("${args[$i]}")
            (( i++ ))
          done
          ;;
        -*)
          fleet_flags+=("$arg")
          (( i++ ))
          ;;
        *)
          positional+=("$arg")
          (( i++ ))
          ;;
      esac
    done

    if (( has_cli_backend == 1 && has_no_worktree == 0 && ${#positional[@]} == 2 )); then
      local session_name="${positional[1]}"
      local target_dir="${positional[2]}"
      if [[ -d "$target_dir" ]]; then
        local target_abs git_dir common_dir
        target_abs="$(cd "$target_dir" && pwd -P)"
        git_dir="$(GIT_OPTIONAL_LOCKS=0 git -C "$target_abs" rev-parse --absolute-git-dir 2>/dev/null || true)"
        common_dir="$(GIT_OPTIONAL_LOCKS=0 git -C "$target_abs" rev-parse --git-common-dir 2>/dev/null || true)"
        if [[ -n "$common_dir" && "$common_dir" != /* ]]; then
          common_dir="$(cd "$target_abs/$common_dir" && pwd -P)"
        fi
        if [[ -n "$git_dir" && "$git_dir" == "$common_dir" ]]; then
          local -a ensure_flags=()
          [[ "${FLEET_AGY_AUTO_SETUP:-0}" == "1" ]] && ensure_flags+=(--setup)
          local wt_dir
          wt_dir="$("$HOME/.local/bin/agy-worktree-ensure" "${ensure_flags[@]}" "$target_abs" "$session_name" </dev/null)" || return $?
          command fleet session agy "$subcmd" "${fleet_flags[@]}" "$session_name" "$wt_dir"
          return $?
        fi
      fi
    fi
  fi

  command fleet "$@"
}

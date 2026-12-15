# tmux-up-layouts

Versioned tmux layouts for webhook-payload work: one YAML file per
arrangement, one entrypoint that builds the session.

## Quick start

    git clone https://github.com/75416/tmux-up-layouts
    cd tmux-up-layouts
    bin/tmux-up --layout webhook

## Flags

| Flag | Default | Meaning |
| --- | --- | --- |
| `-l, --layout NAME` | `base` | layout file to load from `layouts/` |
| `-s, --session NAME` | layout `session` | override the session name |
| `-d, --dry-run` | off | print tmux commands, run nothing |
| `-L, --list` | off | list layout names and exit |
| `-h, --help` | off | print usage |

A bare positional argument is shorthand for `--layout`.

## Layout format

    name: webhook
    session: hooks
    windows:
      - name: api
        panes: 2
        layout: main-horizontal

`panes` is the number of splits in that tmux window and `layout` is passed
straight to `tmux select-layout`. Keep the file flat: the parser reads one key
per line and skips comments.

## Dry run output

    $ bin/tmux-up --layout webhook --dry-run
    tmux new-session -d -s hooks -n api
    tmux split-window -d -t hooks:api
    tmux select-layout -t hooks:api main-horizontal
    tmux new-window -d -t hooks -n worker
    tmux split-window -d -t hooks:worker
    tmux split-window -d -t hooks:worker
    tmux select-layout -t hooks:worker tiled

## Exit codes

| Code | Meaning |
| --- | --- |
| 0 | session built, dry run finished, or session already running |
| 2 | unknown flag |
| 3 | layout file not found |
| 4 | layout declares no windows |

## Notes

- A session with the requested name that already exists is left untouched;
  tmux-up prints a notice and exits 0.
- Layout names map to `layouts/<name>.yaml`. No other directory is scanned.

## Tests

    tests/run.sh

The suite runs `bash -n` over the scripts, validates every layout file, and
checks the dry-run command stream.

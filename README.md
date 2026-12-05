# dotfiles

Personal shell/bootstrap files for bioinformatics workstations.

## Quick install

```bash
git clone https://github.com/jbInf-08/dotfiles.git
cd dotfiles
cp .bashrc ~/.bashrc
cp bioinfo_env.yml ~/
```

For Windows PowerShell profile usage, copy:

```powershell
Copy-Item .\powershell_profile.ps1 $PROFILE.CurrentUserAllHosts -Force
```

## Recommended order

1. Install `micromamba` to `$HOME/bin/micromamba`.
2. Copy `.bashrc` to your home directory.
3. Create the environment: `micromamba env create -f bioinfo_env.yml`.
4. Open a new shell and verify `micromamba activate bioinfo` works.

## Files

- `.bashrc`: interactive shell defaults plus micromamba initialization.
- `bioinfo_env.yml`: reproducible bioinformatics toolchain environment.
- `powershell_profile.ps1`: PowerShell aliases and environment bootstrap.
- `.vimrc`, `.nanorc`, `.emacs`: editor defaults for CLI workflows.
- `wslconfig`: WSL resource/runtime tuning.

## Portable vs machine-specific settings

- Keep shared defaults in tracked files.
- Put machine-specific overrides in local files such as `~/.bash_aliases`, `~/.bashrc.local`, or a private PowerShell profile that dot-sources the tracked one.
- Avoid committing host paths, usernames, or private tokens.

## Rollback

If a profile change causes issues:

1. Restore your previous backup (`cp ~/.bashrc.bak ~/.bashrc` or equivalent).
2. Start a fresh shell and confirm startup succeeds.
3. Reapply changes incrementally from this repo.

## Maintenance

- Keep host-specific aliases in `~/.bash_aliases` so `.bashrc` stays portable.
- Periodically refresh dependencies: `micromamba env update -f bioinfo_env.yml --prune`.

## Layout beyond the profiles

| Path | What it is |
|---|---|
| `bin/` | Small portable tools, installed to `~/bin/` (table below) |
| `install/ubuntu/06-native-docker-engine.sh`, `etc/` | A native Docker Engine inside WSL2, beside Docker Desktop |
| `machine/` | **This workstation only**: its `.wslconfig`, its `~/.bashrc.local` (data paths on F:, ghcup), and wrappers bound to its paths. Kept apart so the tracked profiles stay portable |

`.bashrc` sources `~/.bashrc.local` if it exists. On this workstation that file
is `machine/bashrc.local`; on another machine, write your own.

### `bin/`

| Tool | Does |
|---|---|
| `docker-engine` | Switch the Docker client between Docker Desktop and the native engine; `status` shows both |
| `docker-unstick` | Remove stale socket files that stop Docker Desktop starting (run with Desktop quit) |
| `pip-gutted-scan` | Find pip packages a conda/micromamba transaction has silently broken, in every environment; imports nothing |
| `vault-linkcheck` | Find broken `[[wikilinks]]` in an Obsidian vault (`VAULT_DIR` or an argument; `--headings` checks headings too) |
| `note-check-python`, `note-check-r` | Re-run a note's code blocks and diff the output against what the note prints |
| `verify-install` | Check that the expected tools are present, environment by environment |
| `smoke-test-f1` | End-to-end run of the core alignment and variant-calling toolchain, to catch tools that are present but broken |
| `bgrun` | Run a long job as a transient systemd user unit so it survives the shell that started it |
| `register-jupyter-kernels` | Register every environment that has ipykernel as a Jupyter kernel, so one JupyterLab reaches them all |
| `bowtie2-mm` | bowtie2 with `--mm` forced, for indexes on drvfs mounts where one `read()` cannot load them |
| `qiime` | QIIME 2 run from its official container as if installed |

`machine/bin/` holds `interproscan`, `metaphlan-mpa`, `conda`/`mamba` shims,
`npp`, `notes` and the `cluster-*`/`submit-job` helpers, which hard-code this
workstation's paths or node names. Third-party programs that also live in
`~/bin` (micromamba, nextflow, trim_galore, glow, vg, the Biostar Handbook's
`doctor.py`) are not tracked; reinstall them from upstream.

## Two Docker engines

`install/ubuntu/06-native-docker-engine.sh` installs Docker Engine inside
Ubuntu on its own socket, `/var/run/docker-native.sock` (context
`wsl-native`), so it never collides with Docker Desktop's
`/var/run/docker.sock` (context `default` from Ubuntu), and registers the
nvidia runtime. It was **reconstructed on 2026-12-05 from the live
configuration** after the original was lost and has not been re-run end to
end: read it before running it. Switch engines with `docker-engine`.

Gotcha: both engines can publish the same port without error, and Windows
`localhost` then silently reaches the native one.

## Known gaps

- `bioinfo_env.yml` dates from March 2026 and predates later changes to the
  environment, including its pip packages; micromamba's export does not record
  pip packages, so note them separately when you refresh it.
- The live `~/.bashrc` on this workstation predates the portable split; it is
  equivalent to `.bashrc` plus `machine/bashrc.local`.
- Reference databases (on F:) and the notes vault (a separate private repo)
  are not part of this repository.

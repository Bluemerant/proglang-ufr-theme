# OMP themes

Nine [oh-my-pi](https://github.com/can1357/oh-my-pi) (OMP) TUI themes generated
from the same Uni Freiburg palette:

- `unilight`
- `unidark`
- `univerylight`
- `univerydark`
- `uniblue`
- `unisand`
- `unipink`
- `unigreenlight`
- `unigreendark`

Do not edit the theme JSON by hand — regenerate it from the repository root:

```sh
scripts/generate-omp.sh
```

## Install

Copy the themes into OMP's custom themes directory:

```sh
mkdir -p ~/.omp/agent/themes
cp omp/themes/*.json ~/.omp/agent/themes/
```

Then pick a theme with `/theme`, or configure the appearance slots in
`~/.omp/agent/config.yml`:

```yaml
theme:
  dark: univerydark
  light: unilight
```

OMP follows the terminal appearance and chooses the matching dark or light slot.

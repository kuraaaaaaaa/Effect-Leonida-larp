# Effect Leonida

Presets de baixo custo para rodar o título em PC fraco — **inclusive iGPU AMD** — em cima do
[LarpCity](https://github.com/larpcity/larp).

Este repositório é a árvore de código do LarpCity com **launchers prontos para 4–6 GB e 8 GB de VRAM** e a
documentação de quais switches mexer em cada caso. Não há mudança no tradutor de shaders, no pipeline cache
nem em nenhum caminho quente: só presets (`docs/launchers/*.bat`) e docs. O README original está preservado
em [`README.LarpCity.md`](README.LarpCity.md).

> **Este repositório não contém nenhum arquivo, código ou asset do jogo.** Você precisa da sua própria cópia
> da versão de Xbox Series do título (a pasta com `game_scarlett_master.exe` e os `.rpf`). O projeto não é
> afiliado nem endossado pela desenvolvedora ou publicadora do jogo. Nada aqui distribui conteúdo do jogo.

---

## Resultado no hardware de teste

| | |
|---|---|
| CPU | AMD Ryzen 5 5600GT (6c/12t) |
| GPU | Radeon **Vega 7** (iGPU, sem placa dedicada) |
| RAM | 16 GB |
| VRAM | 8 GB compartilhados (UMA — memória do sistema) |
| Preset | [`docs/launchers/7-Play-LowEnd.bat`](docs/launchers/7-Play-LowEnd.bat) |
| Resultado | **~18 fps** |

Ou seja: uma **iGPU sem VRAM própria**, com a memória dividida com o sistema, sai do "não abre" para um
frame rate estável o suficiente para andar pelo mapa. Não é 60 fps e não vai ser — é o teto do que 4–6 GB de
orçamento e uma Vega 7 entregam.

**Leia os números pelo que eles são:** uma rodada do autor, média de fps, sem 1% low, sem frame-time p99 e sem
perfil de GPU. Trate como "roda", não como benchmark.

---

## O que tem aqui

| Arquivo | Alvo | O que muda |
|---|---|---|
| [`docs/launchers/7-Play-LowEnd.bat`](docs/launchers/7-Play-LowEnd.bat) | 4–6 GB VRAM, CPU fraco, 8–16 GB RAM | `1280x720` + upscale `balanced`, texturas **2 níveis de mip abaixo**, `--stream-budget 1500`, cache de mip `128 MB`, cap de `30 fps`, threads de compilação em `low`, intro/Bink pulados |
| [`docs/launchers/6-Play-SeriesS-8GB.bat`](docs/launchers/6-Play-SeriesS-8GB.bat) | 8–10 GB VRAM | `series-s`, `1920x1080` fixo, `--stream-budget 2500`, intro pulada |

Ambos são o `3-Play-SeriesS-KBM.bat` do upstream com as variáveis abaixo ligadas — nada além do que já está
documentado em [`docs/environment-variables.md`](docs/environment-variables.md):

| Switch | Low-end | 8 GB | Por quê |
|---|---|---|---|
| `--stream-budget` | `1500` | `2500` | Teto do pool de textura/geometria streamada; é o que impede a placa de "transbordar" |
| `LARP_TEXTURE_DETAIL` | `2` | — | Texturas streamadas dois níveis de mip mais grossas, em todas as distâncias |
| `LARP_RESOLUTION` | `1280x720` | `1920x1080` | Menor saída que a camada ainda corrige o pool de UI |
| `LARP_UPSCALER_SCALE` | `balanced` | — | Render interno em parte da saída (~742x417) atrás do upscaler |
| `LARP_KEPT_MIPS_MB` | `128` | — | Cache de mip não usado, do padrão do tamanho da placa para o piso de 128 MB |
| `LARP_FRAME_RATE` | `30` | — | 30 estável ganha de 40–50 com queda |
| `LARP_PRELOAD_THREADS` | `low` | — | Cada worker de compilação custa ~0.5 GB de RAM |
| `LARP_SKIP_INTRO` / `LARP_SKIP_BINK` | `1` | `LARP_SKIP_INTRO=1` | Pula o filme 3840x2160 de 450 frames e os Bink de logo |

Deixados no padrão **de propósito**: `--card-budget` (o orçamento do driver já acompanha o desktop e outros
processos; capar abaixo do real é o que vira `DXGI_ERROR_DEVICE_REMOVED`), `LARP_KEEP_GRAPHICS_PIPELINES` e
`LARP_QUAD_PREWARM` (custam RAM), e geração de quadros (opcional, comentada no launcher).

---

## Como usar

### Opção A — só os launchers (não precisa compilar nada)

1. Baixe o zip **FULL** da última release do LarpCity (`...-windows-nvidia-FULL.zip` ou a release `-amd`)
   — ele é o pacote `Larp\` completo, com `bin\larp.exe`, `bin\dlss\`, `bin\fsr\`, `bin\shader-replace\`.
2. Copie os `.bat` de [`docs/launchers/`](docs/launchers/) para a raiz dessa pasta `Larp\`.
3. Rode `1-Select-Game-Folder.bat` uma vez e aponte para a sua pasta do jogo.
4. Rode `7-Play-LowEnd.bat` (4–6 GB) ou `6-Play-SeriesS-8GB.bat` (8–10 GB).
5. Espere o contador de pipelines chegar em 100% na primeira execução — teclado, mouse e controle ficam
   travados de propósito até a compilação terminar.
6. Em jogo: `F10` → **Graphics preset → performance**.

`2-Fix-NVIDIA-ShaderHeap-RunAsAdmin.bat` é **só NVIDIA** — em AMD (inclusive Vega 7) ignore esse arquivo.
`2b-Optional-Defender-Exclusion-RunAsAdmin.bat` vale a pena em qualquer GPU: a primeira execução escreve
~75.000 arquivos de pipeline pequenos e o scan em tempo real custa alguns por cento da compilação.

### Opção B — compilar do código

Precisa de Rust (veja `rust-toolchain.toml`), Visual Studio Build Tools (C++) e Windows.

```bat
cargo build --release -p larp
```

O `target\release\larp.exe` só roda dentro de uma pasta `Larp\` completa (ao lado de `shader-replace\`,
`dlss\`, `fsr\`) — veja "Running a source build in place" no README original.

---

## Ajustes finos

- **Ainda travando / `-2005270523` / `-1073740791` (`WaterTarget`):** desça `--stream-budget` para `1024`
  (4 GB) ou `2000`, e confirme que a iGPU está sendo usada e não a saída de vídeo do CPU.
- **Quer mais fps:** `LARP_UPSCALER_SCALE=performance` (0.5) ou `ultra performance` (0.333) no launcher.
- **Quer menos borrão:** `LARP_TEXTURE_DETAIL=1` e/ou `balanced` → `quality`.
- **Mais fluido que 30:** no launcher, descomente `LARP_FRAME_GENERATION=2x` e `LARP_FRAME_GENERATOR=mvfg` —
  o gerador de quadros da própria camada, que funciona em qualquer placa (custa GPU e VRAM).
- **RT:** se o driver não expuser DXR tier 1.1, a camada roda sem ray tracing no host e loga um aviso; em
  tier 0.0 ela para no start (exit 78) a menos que `LARP_ALLOW_NO_RT` seja setado — e aí espere stalls.
  Em `F10`, **RT local shadows = Low** costuma ser o primeiro alívio.

---

## Limitações honestas

- **18 fps não é jogável para todo mundo.** É o que a iGPU entrega; o preset faz o jogo rodar, não faz dele
  um jogo de ação a 60.
- **Nenhum switch aqui reescreve, recomprime ou descarta os arquivos de textura do jogo.** `LARP_TEXTURE_DETAIL`
  faz o pager *pedir* mips mais grossos que ele já tem; resolução de textura é do título.
- **iGPU divide memória com o sistema.** Com 16 GB de RAM e 8 GB "de VRAM", sobra pouco para o jogo, o
  Windows e os workers de compilação — daí `LARP_PRELOAD_THREADS=low`. Fechar navegador e overlay ajuda mais
  do que qualquer flag.
- **Os números são de uma máquina só**, sem medição de frame-time. Se você rodar em outro hardware, abra uma
  issue com GPU, driver, preset e o `zip-logs`.
- **Nada foi validado em Linux/Proton** neste fork.

---

## Créditos, base e licença

- **Licença:** [GPL-3.0-or-later](LICENSE), a mesma do upstream. Compartilhar binário exige oferecer o código.
- **Base deste repositório:** [**LarpCity** (`larpcity/larp`)](https://github.com/larpcity/larp), branch `main`.
- **LarpCity** é uma versão modificada do [**VIctory** (Marvisak/VIctory)](https://github.com/Marvisak/VIctory),
  que por sua vez parte do `larp` original de **CNF**. Os nomes de programa e arquivo (`larp.exe`, a pasta
  `Larp\`, `settings.ini`, as variáveis `LARP_*`) são mantidos por compatibilidade.
- **Não é** o `larp-amd`, `VIda-LARP`, Darner ou `larp-amd-linux` — são forks da mesma família, projetos
  separados. Uma build deste repositório mostra `LarpCity ...` no log de início.
- Sem arquivos de jogo, sem assets, sem SDK proprietário. Nenhum binário é distribuído aqui.
# Effect-Leonida

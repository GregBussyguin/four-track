# FourTrack portastudio

Gravador e mixer de 4 pistas em Flutter com interface inspirada em gravadores cassete analógicos (como a série Tascam Portastudio e Fostex X-15), organizado em monorepo com pacote de design system isolado.

---

## Estrutura do monorepo

```text
four-track/
├── melos.yaml                      # Configuração do monorepo
├── packages/
│   └── fourtrack_ds/               # Pacote do design system
│       ├── lib/
│       │   ├── fourtrack_ds.dart   # Exportações públicas
│       │   └── src/
│       │       ├── tokens/         # Cores, tipografia, espaçamentos e tema
│       │       └── components/     # Componentes visuais táteis (faders, knobs, VUs)
│       └── test/
└── apps/
    └── fourtrack_app/              # Aplicativo principal
        ├── lib/
        │   ├── main.dart
        │   └── features/studio/    # Estado e telas do mixer e transporte
        └── test/
```

---

## Componentes da interface

* Quatro canais independentes com controle de ganho (Trim), equalização de duas bandas (Hi e Lo), pan estéreo, botões de mudo e solo, e fader linear de volume.
* Painel de transporte com comandos de gravação, reprodução, pausa, parada, avanço, retrocesso e retorno ao início (RTZ).
* Simulação de fita cassete com bobinas animadas e contador mecânico de 4 dígitos.
* Indicadores visuais de nível: barras de LED por canal e medidores analógicos de agulha (VU) na saída master.
* Ajustes de velocidade de fita (4.75 cm/s e 9.5 cm/s) e controle de variação de afinação (varispeed).

---

## Execução e testes

Para rodar o aplicativo principal:

```bash
cd apps/fourtrack_app
flutter pub get
flutter run
```

Para rodar a suíte de testes:

```bash
# Testes do design system
cd packages/fourtrack_ds && flutter test

# Testes do aplicativo
cd apps/fourtrack_app && flutter test
```

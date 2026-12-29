# GestFin Frontend

Aplicação **Flutter (Web e Android)** voltada para educação financeira pessoal, desenvolvida como projeto acadêmico e integrada à API [`gestfin-apis`](https://github.com/trabalhos-unifametro/gestfin-apis).

- **Produção (GitHub Pages):** https://gestfin.rafaelleonan.com.br
- **API integrada:** https://apigestfin.rafaelleonan.com.br/api/v1

## Stack principal

- **Flutter 3.24+ / Dart 3** (`go_router`, `provider`, `http`, `shared_preferences`, `google_fonts`, `mask_text_input_formatter`)
- **Web (SPA)** via GitHub Pages + **Android (`.apk`)** via GitHub Actions Release Artifact

## Configuração de ambiente (`--dart-define`)

Copie `.env.example` para `.env` (sem commitar segredos):

```bash
cp .env.example .env
```

### Executar localmente (Web)

```bash
flutter pub get
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:5005/api/v1
```

### Build Web (Produção)

```bash
flutter build web --release --base-href / \
  --dart-define=API_BASE_URL=https://apigestfin.rafaelleonan.com.br/api/v1
```

### Build Android APK (Release)

```bash
flutter build apk --release \
  --dart-define=API_BASE_URL=https://apigestfin.rafaelleonan.com.br/api/v1
```

O APK gerado fica em `build/app/outputs/flutter-apk/app-release.apk`.

## Workflows CI/CD

- **Web (GitHub Pages):** [`.github/workflows/gestfin-deploy.yml`](.github/workflows/gestfin-deploy.yml) — compila para web em push na `main`/tags `v*`, aplica `CNAME` (`gestfin.rafaelleonan.com.br`), `.nojekyll` e `404.html`, e publica via `actions/deploy-pages@v4`.
- **Android APK Release:** [`.github/workflows/android-apk.yml`](.github/workflows/android-apk.yml) — gera o `.apk` release em tags `v*` ou `workflow_dispatch`, publica como *artifact* e anexa automaticamente à *GitHub Release* correspondente.

> **Nota sobre assinatura Android:** atualmente o build release utiliza a chave de debug do Gradle apenas para viabilizar distribuição direta do `.apk` de demonstração. Para publicação em loja (Google Play), configure uma keystore própria via *GitHub Secrets*.

## Transparência de uso de IA

- **Classificação:** Apoio Parcial de IA (Evolução/Refatoração/Docs)
- **Detalhes:** Telas, identidade visual e implementação original desenvolvidas manualmente pelo autor na disciplina acadêmica; remoção de dependências exclusivas de Web (`dart:js`/`dart:html`) para compatibilidade Android, padronização via `--dart-define`, workflows de Pages/APK e documentação revisados com apoio de IA sob supervisão do autor.

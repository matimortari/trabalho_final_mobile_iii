# Gôndola

App Flutter para controle de estoque de pequenos comércios/mercearia: cadastro de produtos, movimentações (entrada, saída e perda), alertas de estoque baixo e validade, e consulta de nome pelo código de barras via [Open Food Facts](https://world.openfoodfacts.org/).

## Requisitos

- [Flutter](https://docs.flutter.dev/get-started/install)
- Android Studio / emulador Android **ou** dispositivo físico com USB debugging
- Internet (apenas para buscar produtos pelo código de barras)

Confira a instalação:

```bash
flutter doctor
```

## Como executar

Na raiz do projeto:

```bash
flutter pub get
flutter run
```

Para escolher o dispositivo:

```bash
flutter devices
flutter run -d <id_do_dispositivo>
```

### Emulador Android

1. Abra o **Device Manager** no Android Studio e inicie um AVD.
2. Ou pela linha de comando:

```bash
emulator -list-avds
emulator -avd <nome_do_avd>
flutter run
```

No emulador, a câmera do scanner de código de barras pode ser virtual; em dispositivo físico a experiência é melhor.

## Gerar APK de release

```bash
flutter build apk --release
```

O arquivo fica em:

```text
build/app/outputs/flutter-apk/app-release.apk
```

Para instalar no emulador ou no aparelho conectado:

```bash
flutter install --release
# ou
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

## Uso básico

1. **Início** — resumo: quantidade de produtos, estoque baixo e itens a vencer (3 dias).
2. **Produtos** — lista, busca por nome/código, filtro de estoque baixo e botão **+** para cadastrar.
3. **Novo produto** — nome, categoria, unidade, estoque mínimo, custo e validade. Opcionalmente informe o código de barras e use a lupa (consulta Open Food Facts) ou o ícone de scanner.
4. **Detalhe do produto** — editar, excluir e registrar entrada, saída ou perda.
5. **Movimentações** — histórico recente das operações de estoque.

## Estrutura (visão geral)

```text
lib/
  models/          # Product, StockMovement, ProductInfo
  providers/       # Estado (Provider)
  repositories/    # Acesso ao SQLite
  screens/         # Telas
  services/        # Banco e Open Food Facts
  widgets/         # Componentes reutilizáveis
```

Dados ficam no SQLite local (`sqflite`). Não há backend próprio.

## Permissões (Android)

- **Internet** — consulta Open Food Facts
- **Câmera** — scanner de código de barras (`mobile_scanner`)
- **Notificações** — alertas locais de estoque baixo e validade próxima (Android 13+ pede permissão na abertura)

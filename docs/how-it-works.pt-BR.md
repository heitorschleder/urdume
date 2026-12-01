# Como funciona

Guia de estudo: o que cada parte faz, por que foi feita assim e o que perguntariam numa entrevista sobre ela.

## De onde veio

O app de conta digital do Vintém (P6) tinha um pequeno design system dentro dele: `theme.dart` com os
tokens, e `widgets/` com painel, aviso, rótulo de Sandbox e as linhas do extrato. O Urdume tira isso do
app, troca as cores fixas por uma paleta e acrescenta a paleta do Balaio. O nome é "urdume", os fios
fixos do tear; a Trama (S3, React) é o fio que passa por eles.

## Tokens e paleta: duas coisas diferentes

- **`UrdumeTokens`**: constantes de estrutura (tamanhos de texto, espaçamento de 4 em 4 px, raio de
  4 px, altura de 40 px dos controles). São iguais nos dois produtos, então são `static const`.
- **`UrdumePalette`**: as 22 cores. É uma `ThemeExtension`, então vai dentro do `ThemeData`, e qualquer
  widget lê com `UrdumePalette.of(context)`.

**Pergunta de entrevista:** por que `ThemeExtension` e não só `ColorScheme`? O `ColorScheme` do
Material não tem lugar para pares de status (fundo e texto de sucesso, aviso, perigo, info) nem para as
bordas fraca e forte. A extensão guarda tudo, participa da animação de troca de tema (`lerp`) e o
`buildUrdumeTheme` ainda preenche o `ColorScheme` a partir dela, então os widgets do Material já saem
com as cores certas.

**E se o app esquecer o tema?** `UrdumePalette.of` devolve a paleta do Vintém em vez de dar erro de
nulo. É um padrão razoável para um kit interno; um teste garante isso.

## Acessibilidade testada

- `test/palette_test.dart` calcula o contraste WCAG de cada par texto/fundo usado pelos widgets, nas
  duas paletas (4,5:1 para texto; 3:1 para foco e borda de input). A borda do input do app original
  dava 1,9:1; a paleta usa o valor mais escuro que a Trama já tinha adotado.
- Cor nunca é o único sinal: o `AmountRow` mostra `+` ou `−` e lê "money in", "money out" ou
  "processing" para o leitor de tela. O `Notice` é uma live region, anunciada quando aparece.
- O `SandboxLabel` lê a descrição junto com o texto (o tooltip sozinho não chega a quem usa toque).

## Layout em telas largas

`contentPadding` calcula o recuo lateral para que o conteúdo fique numa coluna de 560 px centralizada; o
`ScreenAppBar` limita o próprio conteúdo à mesma largura, então título e ações ficam alinhados com a
coluna, não nas pontas da janela. Os testes medem isso em 390 px e 1440 px.

## Ícones e os widgets da carteira

O dono pediu telas mais ricas, com ícones. O kit usa o `flutter_lucide` 1.84.0, fixado na versão
exata: é a mesma versão do Lucide que o Trama usa no React, então o ícone de "Pix enviado" ou de
"falhou" é o mesmo no site e no celular. O pacote reexporta `LucideIcons` para o app não precisar de
outra dependência de ícones.

`UrdumeIcon` resolve duas coisas: o tamanho vem da escala (14, 16, 20, 24 px) e a acessibilidade
fica certa por padrão. Sem `label`, o ícone é decoração ao lado de um texto e o leitor de tela o
ignora; com `label`, ele é lido como imagem com aquele nome. Ícone nunca carrega significado
sozinho.

Os widgets novos são os blocos da tela inicial da carteira (U5): `BalanceCard` (o único bloco com
sombra, na cor da marca), `QuickActionBar` (atalhos com alvo de toque de 48 px), `TransactionTile`
(uma `AmountRow` com o ícone do tipo: Pix recebido, Pix enviado, cartão, estorno), `StatusChip`,
`UrdumeAvatar` e `EmptyState`. O `TransactionTile` é lido como "Pix enviado, Pix para Bruno
Souza, processando, saída, R$ 10,00, 14:20" — o tipo vem primeiro, e a direção do dinheiro está em
palavras e no sinal, não só na cor.

O kit também passou para o Flutter 3.50.1, porque a carteira já estava nele: nessa versão o
Material e o Cupertino viraram os pacotes `material_ui` e `cupertino_ui`. Detalhes na
[ADR 0002](adr/0002-icons-and-wallet-widgets.md).

## O que ficou de fora

As linhas de extrato do app dependem dos modelos da carteira (`StatementLine`, `Transfer`). O kit leva só
a linha genérica (`AmountRow`) e o app continua fazendo o mapeamento. Nada especulativo: sem date picker,
sem bottom sheet, porque nenhum app usa.

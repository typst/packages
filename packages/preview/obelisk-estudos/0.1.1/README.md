# Obelisk Estudos

Caderno de estudos em português baseado no Obelisk/Obelisk Lite. Mantém recursos úteis para disciplinas quantitativas e acrescenta ambientes reutilizáveis de anotação e reflexão pessoal para Direito, Administração Pública, humanidades e outras áreas. O público-alvo são falantes de português, especialmente estudantes que se preparam para concursos. Os exemplos jurídicos e de concurso são brasileiros; o layout e os componentes podem ser usados em outras disciplinas e contextos lusófonos.

## Começar pelo Typst Web App

Depois que o pacote for aprovado e publicado no Typst Universe, escolha **Start from template**, procure `obelisk-estudos` e crie um projeto. Abra `main.typ`, compile o exemplo e substitua os títulos, textos e respostas pelo seu material. O exemplo inicial mantém um cenário de concurso e inclui também um capítulo de História para demonstrar o uso fora de Direito e Administração.

## Começar pelo Typst CLI

Depois da publicação, crie uma pasta de projeto com:

```sh
typst init @preview/obelisk-estudos:0.1.1 meus-estudos
```

O último argumento (`meus-estudos`) é o nome da pasta. Compile o arquivo inicial gerado com:

```sh
typst compile meus-estudos/main.typ
```

## Usar os componentes em outro documento

Importe o pacote no seu arquivo Typst. A opção `rotulo-autor` controla o rótulo exibido junto ao nome na capa: use `"estudante"` (padrão) ou `"autor"`.

```typst
#import "@preview/obelisk-estudos:0.1.1": *
#show: init.with(theme: "flexoki-light")

#capa(
  titulo: [Caderno de Estudos],
  subtitulo: [Preparação para o concurso],
  concurso: [Tribunal de Contas do Estado],
  orgao: [TCE],
  autor: [Seu nome],
  rotulo-autor: "autor",
  ano: [2026],
)

#outline()

= Direito Administrativo
== Atos administrativos

#conceito[Motivo][Pressuposto de fato e de direito que fundamenta a prática do ato.]

#reflexao()
```

`#reflexao()` sem argumentos exibe quatro perguntas para orientar o registro. Também é possível preencher qualquer resposta, por exemplo `#reflexao(entendi: [Explique a ideia com suas palavras.])`. As respostas são conteúdo Typst estático, não campos de formulário interativos no PDF.

## Componentes e opções

`init` configura o layout. `capa` recebe `titulo`, `subtitulo`, `concurso`, `orgao`, `autor`, `ano` e `rotulo-autor`. O valor `autor` continua sendo o nome da pessoa; `rotulo-autor` escolhe se a capa o apresenta como **ESTUDANTE** ou **AUTOR**. Valores diferentes de `"estudante"` e `"autor"` produzem uma mensagem de erro clara.

`blank-page`, `sidenote` e `v-step` oferecem recursos de layout. `reflexao` destaca quatro registros pós-estudo: `entendi`, `duvidas`, `conexoes` e `proxima-revisao`. Para anotações gerais, use `conceito`, `norma`, `jurisprudencia`, `questao`, `caso_pratico` e `dica`. Cada ambiente aceita `[conteúdo]` ou `[título][conteúdo]`. Para matérias quantitativas, continuam disponíveis `theorem`, `proposition`, `corollary`, `lemma`, `definition`, `example`, `remark` e `proof`, além dos nomes em português `teorema`, `proposicao`, `corolario`, `lema`, `definicao`, `exemplo`, `observacao` e `prova`.

Por padrão, os ambientes numerados seguem `capítulo.subtítulo.sequência`, por exemplo `1.2.1`: o contador avança dentro do subtítulo de nível 2 e reinicia no próximo subtítulo ou capítulo. Se um ambiente for colocado diretamente sob um capítulo, sem subtítulo, o nível intermediário é `0`. O argumento `headings.thm.numbering` permite personalizar a máscara de numeração.

O argumento `theme` de `init.with(...)` aceita `default`, `monochrome`, `flexoki-light`, `flexoki-dark`, `solarized-light`, `github-light`, `one-light`, `everforest-light`, `catppuccin-latte`, `rose-pine-dawn`, `rose-pine-moon` e `rose-pine`. As configurações de papel, margens, fontes e grade são passadas a `init.with(...)`; dimensões incompatíveis ou negativas geram erros descritivos antes da diagramação.

### Fontes

Os padrões tipográficos são XCharter, TeX Gyre Pagella Math, Hanken Grotesk e IBM Plex Mono. As famílias disponíveis dependem do ambiente: quando o Typst CLI emitir avisos de fonte não encontrada, configure alternativas instaladas no seu sistema. Por exemplo:

```typst
#show: init.with(
  fonts: (
    body: "Noto Serif",
    math: "New Computer Modern Math",
    sans: "Noto Sans",
    mono: "DejaVu Sans Mono",
  ),
)
```

Confira a renderização no Typst Web App e no ambiente local em que pretende compilar, pois fontes substitutas podem alterar a aparência e as quebras de linha.

## Testes locais

No checkout de desenvolvimento, entre na pasta `packages/preview/obelisk-estudos/0.1.1` e execute `sh tests/run.sh`. Os testes compilam o template e todas as paletas, verificam a numeração e os dois rótulos da capa no texto extraído do PDF, e confirmam que dimensões impossíveis são rejeitadas com mensagem clara. A suíte foi validada com Typst 0.15.1.

## Origem e licença

Este projeto é uma adaptação e extensão mantida por Juan Guerra, baseada no Obelisk/Obelisk Lite de atzlt. A base original fornece o sistema de grade tipográfica e parte do layout; esta adaptação acrescenta recursos de estudo em português, ambientes de anotação para outras disciplinas e reflexão pessoal. O projeto não é uma publicação oficial de atzlt. A licença MIT e os avisos de atribuição da base são mantidos no arquivo `LICENSE`.

## English

Portuguese-language study template based on Obelisk/Obelisk Lite, extended with reusable study-note blocks and personal reflection for exam preparation and subjects beyond STEM. The examples focus on Brazilian public exams, but the components are suitable for other Portuguese-language study contexts. The cover can label the named person as **ESTUDANTE** or **AUTOR** with `rotulo-autor: "estudante"` or `rotulo-autor: "autor"`.

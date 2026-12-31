<div align="center">

# Arcane Showdown

**Seis almas no tambor. Uma mesa no fim da rua.**

Um roguelike de duelos de cartas, entre o gótico e o faroeste macabro.
Feito em Godot 4.8, para Windows.

![Menu do jogo](docs/menu.jpg)

</div>

## Antes de tudo: isto é vibe coding

Este projeto foi feito conversando com uma inteligência artificial, e prefiro deixar isso claro logo no começo.

Sou programador iniciante, de **JavaScript**. Não mexo com Godot nem com GDScript, a linguagem usada aqui. Eu descrevi o jogo que queria, muitas vezes falando em voz alta, disse o que estava ruim e pedi de novo. Quem escreveu o código foi o **Claude**, da Anthropic, pelo Claude Code.

| Parte | Quem fez |
|---|---|
| Ideia, clima, regras de base, escolhas e reprovações | Eu |
| Código, testes e ajuste das regras | Claude |
| História e textos, a partir do que pedi | Claude |
| Este README | Claude, a meu pedido |
| Retratos dos personagens | Gerados por mim no ChatGPT, com prompts escritos pelo Claude (o do Silas serviu de referência) |
| Cenários, mapa, bonecos 3D, cartas, ícones e interface | Desenhados por código escrito pelo Claude |
| Efeitos sonoros | Gravações livres de vários autores, escolhidas e cortadas pelo Claude |
| Músicas | Scott Buckley, músico de verdade, com licença livre |

Então este repositório não mostra o que eu sei programar. O que eu estudo é JavaScript, e nada aqui foi escrito nele. É um experimento pessoal, para ver até onde uma ideia chega desse jeito.

## A história

Deus morreu no verão de 1871. O corpo caiu no deserto, e ninguém rezou: vieram com pás. Dos ossos tiraram o Chumbo. Do sangue, a Praga. Da pele, o Sudário.

Em volta da ferida cresceu uma cidade, Santa Agonia. No centro dela, o Barão Asmodeu junta almas para ocupar o trono vazio. O jogo de cartas dele se chama **Ritual**. Quem perde vira bala na arma do Barão.

![A abertura do jogo, em forma de jornal](docs/historia.jpg)

## Como se joga

- Os dois duelistas escolhem uma carta em segredo e sacam juntos.
- **Chumbo** vence **Praga**, **Praga** vence **Sudário**, **Sudário** vence **Chumbo**.
- Se os naipes forem iguais, vence o maior calibre.
- Cada derrota custa almas do seu tambor. Sem almas, acabou.
- As **Cinzas** pagam a habilidade do personagem e a aposta.
- São sete noites até o Barão. No mapa, as trilhas se dividem, e você escolhe **quem enfrentar** em cada noite. Um boneco 3D do seu personagem anda até lá.
- Quem você já matou pode estar esperando mais à frente, mais forte.
- Vitórias rendem **óbolos**, as moedas dos olhos dos mortos. O Vendedor de Almas troca por cartas, relíquias, itens de uso único, cura e forja.
- São 30 cartas, dez por naipe. Antes de cada jornada você **monta o seu baralho** com dez delas. As cartas que ganha ou compra entram na sua coleção para sempre.
- Cada rodada tem um **pavio** de 45 segundos, e a primeira dura mais. Se ele acabar, a carta sai sozinha. Dá para usar 90 segundos ou desligar no menu.
- A jornada **se salva sozinha**, até no meio de um duelo. Perdeu, começa de novo.

![Um duelo](docs/duelo.jpg)

São quatro personagens, cada um com habilidade e final próprios, e oito rivais.

## Para quem quer sofrer mais

- **Sete pecados**: níveis de dificuldade que se somam. Vencer no nível mais alto libera o próximo, e cada pecado paga mais pontos.
- **Pontuação e recordes**: vencer sem perder almas, em poucas rodadas ou numa revanche vale mais. Abandonar uma jornada para começar outra conta como derrota.
- **Ritual do Dia**: uma jornada por dia, igual para todo mundo, até no baralho. Só a primeira tentativa vale.
- **Código da jornada**: mande o código a um amigo, e ele joga o mesmo mapa, com os mesmos rivais e a mesma loja.

Os recordes ficam só no seu computador. Não há placar pela internet.

| Personagens | Mapa |
|---|---|
| ![Escolha de personagem](docs/personagens.jpg) | ![O mapa, com as trilhas até o Barão](docs/caminho.jpg) |

| Montar o baralho | Loja |
|---|---|
| ![A coleção de cartas e o baralho escolhido](docs/baralho.jpg) | ![A carroça do Vendedor de Almas](docs/loja.jpg) |

## Como abrir

Ainda não há versão pronta para baixar aqui. Para jogar pelo projeto:

1. Baixe o [Godot 4.8](https://godotengine.org/download).
2. Baixe este repositório em **Code > Download ZIP** e descompacte.
3. No Godot, clique em **Importar**, escolha o arquivo `project.godot` e aperte **F5**.

Dá para jogar com mouse ou só com o teclado. **Esc** pausa e **F11** alterna a tela cheia.

## O que ainda falta

- Salvar no meio de uma jornada
- Mais rivais
- Modo online, que por enquanto é só uma vontade

O equilíbrio foi testado mais por partidas automáticas do que por gente jogando. Pode haver rivais fáceis ou difíceis demais.

## Pastas

| Pasta | O que tem |
|---|---|
| `scripts/core` | Regras do duelo, cartas, personagens, mapa, loja, recordes e save |
| `scripts/ui` | Telas, efeitos e som |
| `assets` | Imagens, letras, sons e músicas |
| `tools` | Scripts que geram a arte e o ícone e cortam os efeitos sonoros |
| `tests` | Testes das regras e partidas automáticas |

## Créditos e licenças

**Músicas**, de [Scott Buckley](https://www.scottbuckley.com.au), com licença [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/): *A Dragon's Lullaby*, *Katabasis I*, *Juggernaut*, *Eyes In The Void* e *Desperation*.

**Efeitos sonoros**, em domínio público (CC0): Shark_Anthony, LilMati, csaszi, Breviceps, cedarstudios, shelbyshark, serøutōnin--deprivəd, timgormly, dsp9000, daandraait, MKzing e aoristos, do [Freesound](https://freesound.org), e [Kenney](https://kenney.nl). Os links de cada som estão em `tools/original/sons/LICENCA.txt`.

**Letras**, com licença SIL Open Font: *Pirata One*, de Rodrigo Fuenzalida e Nicolas Massi, e *IM Fell English*, de Igino Marini.

**Motor**: [Godot Engine](https://godotengine.org).

Não escolhi uma licença para o resto do projeto. Se quiser usar alguma parte, fale comigo antes.
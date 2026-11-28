#set text(lang: "pt")
#import "@preview/fine-lncs:0.6.5": author, institute, lncs, proof, theorem

#set text(lang: "pt")

#let inst_uminho = institute(
  "Universidade do Minho",
  addr: "",
)

#show: lncs.with(
  title: "TP 2: Protocolo IPv4",
  // Opt.: Set this, if the title is too long to avoid linebreaks in the header of odd pages
  // running-title: "Short version of contribution title",
  // running-author: "Override the default author shortening",
  authors: (
    author(
      "Pedro Rosa",
      insts: (inst_uminho),
      oicd: "a116276",
    ),
    author(
      "David Lobo",
      insts: (inst_uminho),
      oicd: "a114812",
    ),
    author("Esteban Yepez", insts: (inst_uminho), oicd: "a117634"),
  ),
  // bibliography: bibliography("refs.bib"),
  // optional configuration of page (takes all page parameter)
  // page_config: (paper: "a4")
)

= Parte 1

= Parte 2

== Atribuição de endereços
=== Pergunta 1
Atribua um conjunto de *endereços IP classe B válidos* (públicos) aos diversos  sistemas da SCR, devendo o seu nº de grupo estar presente *no segundo octeto*  da componente de rede. Use máscaras (prefixos) de rede que respeitem a divisão  clássica de endereçamento por classes (ver a tabela em anexo). #underline[O  endereçamento entre os routers deve manter-se inalterado.]

*a)* Apresente uma imagem com o esquema de endereçamento usado na  rede da SCR. Teste a conetividade e #underline[*chame o docente*] para demonstrar a  correta conectividade atingida.

*b)* Escolha um endereço IP atribuido a uma interface de rede e, recorrendo  ao operador lógico AND, explique como a máscara de rede permite  identificar as suas componentes de rede e de _host_?

*c)* Faria sentido o CORE atribuir um endereço IP aos _switches_? Justifique.

a) Para cumprir os requisitos pedidos, foram atribuídas quatro redes públicas distintas de Classe B (com a máscara clássica `/16` ou `255.255.0.0`), mantendo o número do grupo (`21`) fixo no segundo octeto e preservando o endereçamento interno original (`10.0.x.0/24`) entre os routers:

- Rede do _router_ `n5` / Switch `n1` (`129.21.0.0/16`): Interface do router `n5` com o endereço `129.21.0.1/16`, computador `n8` com `129.21.0.3/16` e computador `n9` com `129.21.0.2/16`.

- Rede do _router_ `n3` (`130.21.0.0/16`): Interface do router `n3` com o endereço `130.21.0.1/16` e computador `n10` com `130.21.0.2/16`.

- Rede do _router_ `n4` (`131.21.0.0/16`): Interface do router `n4` com o endereço `131.21.0.1/16` e terminal `MAQUINA` com `131.21.0.42/16`.

- Rede do _router_ `n6` (`132.21.0.0/16`): Interface do router `n6` com o endereço `132.21.0.1/16` e computador `n11` com `132.21.0.9/16`.

(Nota: Basta anexar a captura de ecrã da topologia configurada no simulador CORE.)

Para garantir e testar a conectividade, configurou-se em cada terminal o respetivo router local como _default gateway_ e garantiu-se o encaminhamento (através dos protocolos de _routing_ nos routers). Por fim, executaram-se comandos `ping` entre os diferentes terminais (por exemplo, a partir do `n8` para os endereços `130.21.0.2`, `131.21.0.42` e `132.21.0.9`), confirmando que todos os pacotes chegam ao destino sem perdas.

b) Escolhendo, por exemplo, o endereço atribuído ao computador `n8` (`129.21.0.3`) com a máscara de Classe B `255.255.0.0` (`/16`), podemos separar a parte que identifica a rede da parte que identifica o equipamento (_host_) convertendo ambos os valores para binário e aplicando a operação lógica AND bit a bit (onde o resultado só é `1` se ambos os bits forem `1`):

- Endereço IP (`129.21.0.3`): `10000001 . 00010101 . 00000000 . 00000011`

- Máscara de Rede (`255.255.0.0`): `11111111 . 11111111 . 00000000 . 00000000`

- Resultado (IP AND Máscara): `10000001 . 00010101 . 00000000 . 00000000` --> `129.21.0.0`

Como a máscara permite identificar cada componente:

- Componente de Rede: Os bits a `1` na máscara (os primeiros 16 bits) preservam exatamente os bits originais do endereço IP durante a operação AND. Isto revela que o endereço pertence à rede `129.21.0.0`.

- Componente de Host: Os bits a `0` na máscara (os últimos 16 bits) anulam a parte final do endereço IP na operação AND, indicando quais são os bits reservados para identificar o equipamento dentro dessa rede — neste caso, `0.3` (que corresponde ao _host_ número 3 da rede `129.21.0.0`).

c) Não, não faria sentido. Um _switch_ tradicional opera na Camada 2 (Ligação de Dados) do modelo OSI e encaminha tramas (_frames_) com base nos endereços físicos (MAC) das placas de rede, sendo completamente transparente ao endereçamento lógico de Camada 3 (IP).

Como os _switches_ no CORE atuam apenas como concentradores para interligar os terminais (`n8` e `n9`) ao router (`n5`) dentro da mesma rede local, não participam no encaminhamento de pacotes entre redes distintas nem precisam de um endereço IP para cumprir a sua função de comutação. (A única exceção na prática real seria em _switches_ geríveis que precisassem de um IP apenas para administração remota, o que não se aplica ao encaminhamento de tráfego na topologia).

== Definição de Sub-redes
=== Pergunta 1
Considere que dispõe apenas do endereço de rede que atribuiu anteriormente ao  departamento A para definir, por _subnetting_, um novo esquema de  endereçamento para as redes de todos os departamentos da SCR. Atribua  endereços às interfaces das subredes, reservando pelo menos cinco subredes  para uso futuro. Assuma que todos os endereços das sub-redes são usáveis.

*a)* Apresente uma imagem que mostre claramente o esquema de  endereçamento de subredes adotado. Deve justificar as opções tomadas.

*b)* Qual a máscara de rede que usou (em formato CIDR, decimal e binário)?  Quantos hosts IP pode interligar no máximo em cada departamento?  Quantos endereços de sub-rede ficam disponíveis para uso futuro?  Justifique.

*c)* Indique a gama de endereços IP disponíveis para cada departamento,  tendo em atenção os endereços reservados.

*d)* Garanta e verifique que a conectividade IP entre os vários  departamentos é mantida. Explique como procedeu e chame o docente  para demonstrar a correta conetividade atingida.

a) Partindo da rede base de Classe B `129.21.0.0/16`, optou-se por pedir emprestados 5 _bits_ à parte de _host_, passando assim para o prefixo `/21`.

Justificação das opções tomadas:

1. Necessidade de sub-redes: A topologia da SCR precisa de 4 sub-redes para os departamentos atuais (ligados aos routers `n5`, `n3`, `n6` e `n4`) e de uma reserva de pelo menos 5 sub-redes para crescimento futuro. Isto significa que precisamos de, no mínimo, 9 sub-redes ($4 + 5 = 9$).

2. Escolha dos bits: Utilizar apenas 3 bits daria 8 sub-redes ($2^3 = 8$), o que não chega. Usar 4 _bits_ daria 16 sub-redes ($2^4 = 16$), que já serviria, mas deixaria pouca margem. Ao escolher 5 _bits_, obtemos 32 sub-redes ($2^5 = 32$), garantindo bastante folga para o futuro sem comprometer o número de equipamentos por departamento.

3. Salto entre sub-redes: Com a máscara `/21`, ocupamos 5 bits do terceiro octeto para identificar a sub-rede e deixamos os restantes 3 _bits_ para os _hosts_. Na prática, isto cria blocos com um incremento de 8 no terceiro octeto ($2^3 = 8$), originando as redes `129.21.0.0`, `129.21.8.0`, `129.21.16.0`, `129.21.24.0`, e assim sucessivamente.

#figure(
  image(
    "/imgs/TopologiaN.jpg",
    width: 100%,
  ),
  caption: [Topologia da rede da SCR com o esquema de endereçamento por sub-redes (/21) configurado no CORE.],
) <fig:topologia-subredes>

A topologia apresentada na @fig:topologia-subredes documenta a configuração de endereçamento no simulador CORE. Os endereços visíveis correspondem às quatro sub-redes atribuídas aos departamentos.

b)
- Máscara de rede utilizada:
  - *CIDR:* `/21`
  - *Decimal:* `255.255.248.0`
  - *Binário:* `11111111.11111111.11111000.00000000`

- Número máximo de _hosts_ IP por departamento:
  - Com o prefixo `/21`, restam 11 bits para endereçar equipamentos ($32 - 21 = 11$), o que dá um total de 2048 endereços por sub-rede ($2^{11} = 2048$).
  - Retirando o primeiro endereço (reservado para identificar a rede) e o último (reservado para _broadcast_), cada departamento consegue interligar no máximo 2046 _hosts_ ($2^{11} - 2$).

- *Sub-redes disponíveis para uso futuro:*
  - Assumindo que todas as sub-redes criadas podem ser utilizadas (incluindo a primeira e a última), temos 32 sub-redes no total ($2^5 = 32$).
  - Como já atribuímos 4 sub-redes aos departamentos existentes (`129.21.0.0/21`, `129.21.8.0/21`, `129.21.16.0/21` e `129.21.24.0/21`), sobram 28 sub-redes livres ($32 - 4 = 28$) para expansões futuras.


Tendo em conta que, em cada sub-rede, o primeiro endereço está reservado para identificar a própria rede e o último serve como endereço de *broadcast*, os intervalos de endereços IP utilizáveis pelos equipamentos de cada departamento ficam distribuídos da seguinte maneira:

- *Departamento A (ligado aos routers `n5` e `n1`):* Utiliza a sub-rede `129.21.0.0/21`. A gama de endereços IP disponíveis para os equipamentos vai de `129.21.0.1` a `129.21.7.254`, estando o endereço `129.21.7.255` reservado para _broadcast_. Na topologia configurada no CORE, o IP `129.21.0.1` foi atribuído à interface do router `n5`, enquanto os endereços `129.21.0.2` e `129.21.0.3` foram atribuídos aos computadores `n8` e `n9`, respetivamente.

- *Departamento B (ligado ao router `n4`):* Utiliza a sub-rede `129.21.8.0/21`. Os endereços IP utilizáveis situam-se entre `129.21.8.1` e `129.21.15.254`, sendo o `129.21.15.255` o endereço de _broadcast_. Na topologia, o router `n4` ficou com o endereço `129.21.8.1` e o terminal (`MAQUINA`) com o endereço `129.21.8.2`.

- *Departamento C (ligado ao router `n3`):* Utiliza a sub-rede `129.21.16.0/21`. A gama disponível para atribuição aos equipamentos vai de `129.21.16.1` a `129.21.23.254`, ficando o `129.21.23.255` reservado para _broadcast_. No simulador, o router `n3` recebeu o endereço `129.21.16.1` e o computador `n10` o endereço `129.21.16.2`.

- *Departamento D (ligado ao router `n6`):* Utiliza a sub-rede `129.21.24.0/21`. Os endereços IP disponíveis vão de `129.21.24.1` a `129.21.31.254`, com o endereço `129.21.31.255` reservado para _broadcast_. Na topologia, o router `n6` utiliza o endereço `129.21.24.1` e o computador `n11` o endereço `129.21.24.2`.

- *Sub-redes reservadas para uso futuro:* As restantes 28 sub-redes, que vão desde o bloco `129.21.32.0/21` até ao bloco `129.21.248.0/21` (disponibilizando endereços utilizáveis entre `129.21.32.1` e `129.21.255.254`, respeitando os respetivos endereços de rede e de _broadcast_ de cada bloco), ficam inteiramente livres para futuras expansões da rede da SCR.

== Encaminhamento IP

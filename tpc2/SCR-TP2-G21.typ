#set text(lang: "pt")

#import "@preview/fine-lncs:0.6.5": author, institute, lncs, proof, theorem

#let inst_uminho = institute(
  "Universidade do Minho",
  addr: "Largo do Paço 4704-553 Braga",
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
    author(
      "Esteban Yepez",
      insts: (inst_uminho),
      oicd: "a117634",
    ),
  ),
  // bibliography: bibliography("refs.bib"),
  // optional configuration of page (takes all page parameter)
  // page_config: (paper: "a4")
)

= Datagramas IP e Fragmentação
== Captura de tráfego IP
=== Pergunta 1
Para verificar o comportamento do traceroute, implemente no CORE a topologia  apresentada na @fig:ex-topologia. Atribua às redes com _hosts_ os endereços 200.\<nº grupo\>.\<nº grupo\>.X/24, 201.\<nº  grupo\>.\<nº grupo\>.X/24, 202. ... e 203. ..., respetivamente. Em X, mantenha o valor atribuído automaticamente pelo CORE. Nas restantes redes use  os endereços atribuídos pelo CORE. Escolha um _host_ e chame-lhe PC1. Atribua o nome PC2 ao _host_ diametralmente oposto ao PC1. Coloque esses nomes nos respetivos _hosts_ da topologia e arranque a rede. Active o Wireshark no _host_ PC1. Recorde que no CORE poderá não haver conectividade  IP imediata entre os _hosts_ até que o anúncio das rotas estabilize.

#figure(
  image(
    "/imgs/ex-topologia1.png",
    width: 100%,
  ),
  caption: [Topologia física da rede.],
) <fig:ex-topologia>

#v(0.5em)
*a)* Numa shell do PC1, execute o comando `traceroute` para o endereço IP do  PC2. Execute-o com a opção `–I` e depois sem esta opção. Registe e analise  o tráfego enviado e recebido pelo PC1 decorrente do traceroute, em  ambos os casos. Comente as diferenças observadas.

*b)* Qual deve ser o valor inicial mínimo do campo TTL para alcançar o PC2?  Verifique na prática que a sua resposta está correta.

*c)* Com base na informação obtida pelo `traceroute –I`, responda:

#pad(left: 2em)[
  *i.* Quais são os _routers_ percorridos pelos pedidos gerados pelo  traceroute?
]

#pad(left: 2em)[
  *ii.* As rotas seguidas pelos pacotes de pedido e resposta são iguais,  mas em sentidos contrários? Justifique. (Sugestão: no PC2, faça  traceroute para o PC1 e identifique os _routers_ percorridos).
]

*d)* Calcule o valor médio do tempo de ida-e-volta (_Round-Trip Time_) obtido, indicando de forma clara como obteve esse valor. Para melhorar a média, use seis _probe packets_, usando para tal a opção `-q`.

==== Resposta:

#figure(
  image(
    "/imgs/topologia-base.png",
    width: 85%,
  ),
  caption: [Topologia da rede implementada no simulador CORE com o endereçamento IPv4 do grupo 21.],
) <fig:topologia-base>

*a)*

#figure(
  image(
    "/imgs/pergunta1-a.png",
    width: 85%,
  ),
  caption: [Execução dos comandos `traceroute -I` e `traceroute` (UDP) no terminal do PC1.],
) <fig:traceroute1>

Ao executar `traceroute -I 202.21.21.20` e `traceroute 202.21.21.20` no terminal do `PC1` (@fig:traceroute1), ambos os comandos descobrem exatamente a mesma rota de 4 saltos até ao `PC2` (`200.21.21.1` $arrow.r$ `10.0.8.2` $arrow.r$ `10.0.6.1` $arrow.r$ `202.21.21.20`). No entanto, a análise do tráfego capturado na interface `eth0` do `PC1` no Wireshark (aplicando o filtro `icmp || udp`) evidencia diferenças fundamentais ao nível dos protocolos utilizados:

#figure(
  image(
    "/imgs/pergunta1-a1.png",
    width: 85%,
  ),
  caption: [Captura no Wireshark (interface `eth0` do PC1) do tráfego gerado pelo comando `traceroute -I 202.21.21.20`.],
) <fig:wiresharkI>

- Com a opção `-I` (@fig:wiresharkI): O `traceroute` envia pedidos _ICMP Echo (ping) request_ (`200.21.21.20` $->$ `202.21.21.20`, pacotes `#84`, `#86`, `#88` e `#90`) incrementando sucessivamente o campo `TTL` de 1 a 4. Os três _routers_ intermédios devolvem mensagens _ICMP Time-to-live exceeded_ a partir de `200.21.21.1` (`#85`), `10.0.8.2` (`#87`) e `10.0.6.1` (`#89`). Quando a sonda atinge o destino final com `TTL` suficiente, o `PC2` responde com uma mensagem *ICMP Echo (ping) reply* (`#91`).

#figure(
  image(
    "/imgs/pergunta1-a2.png",
    width: 85%,
  ),
  caption: [Captura no Wireshark (interface `eth0` do PC1) do tráfego gerado pelo comando `traceroute 202.21.21.20` (UDP).],
) <fig:wiresharkrawr>

- Sem a opção `-I` (@fig:wiresharkrawr): Por omissão em sistemas Linux, o `traceroute` envia datagramas UDP destinados a portas altas não utilizadas (começando em `33434` e incrementando a porta a cada sonda, visível nos pacotes `#166` a `#172` com portas destino `33443` a `33449`). Os _routers_ intermédios continuam a responder com _ICMP Time-to-live exceeded_ quando o `TTL` expira, mas ao alcançar o destino final (`202.21.21.20`), como não existe nenhum serviço à escuta nessas portas UDP, o `PC2` responde com uma mensagem de erro _ICMP Destination unreachable (Port unreachable)_ (Tipo 3, Código 3).


*b)* O valor inicial mínimo do campo `TTL` necessário para alcançar o `PC2` a partir do `PC1` é `4`. Como existem três _routers_ intermédios no percurso (`n6`, `n5` e `n9`) e cada equipamento de Camada 3 decrementa o `TTL` em uma unidade antes de reencaminhar o pacote, um datagrama enviado com `TTL = 3` expira no último _router_ (`10.0.6.1`), sendo necessário iniciar com `TTL = 4` para atingir o `PC2` (`202.21.21.20`).


#figure(
  image(
    "/imgs/pergunta1-b.png",
    width: 85%,
  ),
  caption: [Verificação prática do valor mínimo de `TTL = 4` através das opções `-f` e `-m` do `traceroute`.],
) <fig:verB>

Na prática, comprovou-se este comportamento no terminal do `PC1` (@fig:verB):
- Executando `traceroute -I -f 4 -m 4 202.21.21.20` (iniciando diretamente com `TTL = 4`), a sonda alcança imediatamente o destino final `202.21.21.20`.
- Executando `traceroute -I -f 3 -m 4 202.21.21.20`, verifica-se que com `TTL = 3` a sonda fica retida no 3.º salto (`10.0.6.1`), só atingindo o `PC2` no 4.º salto quando o `TTL` passa a `4`.

*c)* Com base na saída do comando `traceroute -I 202.21.21.20` (@fig:traceroute1) e no esquema de endereçamento da rede (@fig:topologia-base):

#figure(
  image(
    "/imgs/pergunta1-cii.png",
    width: 85%,
  ),
  caption: [Execução de `traceroute -I 200.21.21.20` a partir do PC2 para verificação da simetria da rota.],
) <fig:tracePC2>

+ Routers percorridos pelos pedidos gerados pelo `traceroute`:
  + `n6` (interface `eth1`: `200.21.21.1`) — primeiro salto (_default gateway_ do `PC1`).
  + `n5` (interface `eth2`: `10.0.8.2`) — segundo salto.
  + `n9` (interface `eth2`: `10.0.6.1`) — terceiro salto (_router_ diretamente ligado à rede do `PC2`).
  (Nota: o 4.º salto corresponde já ao destino final, `PC2`, com o endereço `202.21.21.20`).

+ Simetria entre as rotas de ida e volta:
  Sim, nesta topologia as rotas seguidas pelos pacotes de pedido e resposta são iguais, mas em sentidos contrários (rotas simétricas). Ao executar o comando `traceroute -I 200.21.21.20` a partir do `PC2` em direção ao `PC1` (@fig:tracePC2), obtém-se o percurso inverso:
  + `n9` (interface `eth1`: `202.21.21.1`)
  + `n5` (interface `eth3`: `10.0.6.2`)
  + `n6` (interface `eth3`: `10.0.8.1`)
  + `PC1` (`200.21.21.20`)
Os _routers_ atravessados são exatamente os mesmos pela ordem inversa (`n9` $arrow.r$ `n5` $arrow.r$ `n6`), pois o protocolo de encaminhamento dinâmico utilizado no CORE (OSPF) calcula o caminho mais curto com base em métricas simétricas nas ligações entre os _routers_.

d)
Para calcular o valor médio do tempo de ida-e-volta (_Round-Trip Time_ — RTT) até ao `PC2` com maior precisão, executou-se o comando `traceroute -I -q 6 202.21.21.20` (@fig:RTT), enviando seis _probe packets_ por cada salto.

#figure(
  image(
    "/imgs/pergunta1-d.png",
    width: 85%,
  ),
  caption: [Medição de RTT utilizando seis pacotes de sonda (`-q 6`) no comando `traceroute -I`.],
) <fig:RTT>

Considerando os seis valores de RTT obtidos no 4.º salto (correspondente ao destino final `202.21.21.20`):
$ "RTT" = {0.063" ms", 0.011" ms", 0.008" ms", 0.008" ms", 0.008" ms", 0.008" ms"} $

Calcula-se a média aritmética somando as seis medições e dividindo pelo número de pacotes enviados ($N = 6$):
$ "RTT"_"médio" = (0.063 + 0.011 + 0.008 + 0.008 + 0.008 + 0.008) / 6 = 0.106 / 6 approx 0.0177" ms" $

(Nota: a primeira sonda apresenta um tempo ligeiramente superior — `0.063 ms` — devido ao preenchimento inicial das tabelas ARP e caches de encaminhamento, estabilizando nos pacotes seguintes em `0.008 ms`).

=== Pergunta 2
Use agora o traceroute na sua máquina nativa. (N.B.: o tracert disponibilizado  no Windows não permite mudar o tamanho das mensagens a enviar. Porém, no  Linux/Mac, o traceroute permite indicar o tamanho do pacote ICMP através da  linha de comando, a seguir ao _host_ de destino - ver `man traceroute`. Por exemplo,  `traceroute -I router-di.uminho.pt  512`).  Usando o Wireshark, capture o tráfego gerado pelo seguinte comando:       `traceroute -I marco.uminho.pt` (Linux/Mac); `tracert marco.uminho.pt` (Windows).  Pare a captura. Com base no tráfego capturado, identifique os pedidos ICMP  Echo Request e o conjunto de mensagens devolvidas como resposta. Selecione a primeira mensagem ICMP capturada e centre a análise no nível  protocolar IP (expanda o tab correspondente na janela de detalhe do Wireshark). Através da análise do cabeçalho IP diga:

#v(0.5em)

*a)* Qual é o endereço IP da interface ativa do seu computador?

*b)* Qual é o valor do campo Protocolo? O que identifica?

*c)* Quantos bytes tem o cabeçalho IPv4? Porque razão essa informação está  presente no cabeçalho IP, ao contrário do cabeçalho MAC?

*d)* Quantos bytes tem o campo de dados (payload) do datagrama? Como se  calcula o tamanho do payload?

*e)* O datagrama IP foi fragmentado? Justifique.

*f)*  Ordene os pacotes capturados de acordo com o endereço IP fonte, e  analise a sequência de tráfego ICMP gerado a partir do endereço IP  atribuído à interface da sua máquina. Para a sequência de mensagens  ICMP enviadas pelo seu computador, indique que campos do cabeçalho  IP variam de pacote para pacote.

*g)* Ordene o tráfego capturado por endereço destino e encontre a série de  respostas ICMP TTL exceeded enviadas ao seu computador.

#pad(left: 2.5em)[
  *i.* Qual é o valor do campo TTL? Esse valor permanece constante  para todas as mensagens de resposta ICMP TTL exceeded  enviados ao seu _host_? Porquê?
]
#pad(left: 2.5em)[
  *ii.* Porque razão as mensagens de resposta ICMP TTL Exceeded são  sempre enviadas na origem com um valor TTL relativamente  alto?
]

*h)* Num browser introduza a URL https://traceroute-online.com, para aceder  ao serviço de traceroute alojado num servidor dos E.U.A.. A partir daí  faça traceroute para marco.uminho.pt e aguarde pelos resultados.

#pad(left: 2.5em)[
  *i.* Comente a rota obtida, destacando os aspetos que considera mais  significativos.
]

#pad(left: 2.5em)[
  *ii.* Analisando os tempos de resposta e as perdas de pacotes, diga,  justificando, se nessa rota há algum nó com um possível  congestão de tráfego e/ou problema de outra natureza.
]

==== Resposta:

#figure(
  image(
    "/imgs/RespostaQ2ABCDE.png",
    width: 85%,
  ),
  caption: [Captura do Wireshark com o detalhe do cabeçalho IPv4 da primeira mensagem ICMP enviada pelo comando _traceroute_.],
) <fig:respostaQ2abcde>


*a)* Como se pode observar na @fig:respostaQ2abcde o endereço IPv4 atribuído à interface de rede ativa do computador de origem (`Source Address`) é `172.26.156.27`.

*b)* No cabeçalho _Internet Protocol Version 4_, o campo _Protocol_ apresenta o valor decimal `1` (que corresponde a `0x01` em hexadecimal), indicado no Wireshark como `Protocol: ICMP (1)`.

Este campo serve para identificar qual é o protocolo da camada superior cujos dados estão encapsulados no _payload_ do datagrama IP — neste caso, indica ao equipamento de destino que deve entregar os dados recebidos ao módulo do protocolo ICMP (_Internet Control Message Protocol_).

*c)* O cabeçalho IPv4 tem `20 bytes` (`Header Length: 20 bytes (5)`).

Esta informação tem de estar explicitamente indicada no cabeçalho IP (através do campo IHL - _Internet Header Length_) porque o tamanho do cabeçalho IPv4 é variável: embora o tamanho base mínimo seja de 20 bytes, este pode crescer até 60 bytes caso sejam incluídas opções adicionais (_IP Options_). Assim, o recetor precisa de ler este campo para saber exatamente onde termina o cabeçalho IP e onde começam os dados (_payload_).

Pelo contrário, no cabeçalho MAC (Ethernet II) essa informação é desnecessária porque o cabeçalho Ethernet tem sempre um tamanho fixo de 14 bytes (6 bytes para o MAC de destino, 6 bytes para o MAC de origem e 2 bytes para o campo _EtherType_), permitindo ao equipamento saber de antemão onde começam os dados sem precisar de um campo de comprimento de cabeçalho.

*d)* O campo de dados (_payload_) deste datagrama IPv4 tem `40 bytes`.

Para calcular o tamanho do _payload_, subtrai-se o tamanho do cabeçalho IPv4 (`Header Length`) ao tamanho total do datagrama (`Total Length`), ambos presentes no cabeçalho IP:

$ "Payload" = "Total length" - "Header Lenght" = 60 - 20 = 40 "bytes" $

*e)* Não, o datagrama IP não foi fragmentado.
Podemos confirmar isso através da análise conjunta de dois indicadores no cabeçalho IPv4:

#pad(left: 2em)[
  1. O campo _Fragment Offset_ tem o valor `0`, indicando que os dados começam no início do datagrama original.
  2. A _flag_ MF (More Fragments) encontra-se desativada (`0`), o que confirma que não existem outros fragmentos a seguir a este (além de o tamanho total de `60 bytes` ser muito inferior ao MTU de `1500 bytes` da rede Ethernet).
]

#figure(
  image(
    "/imgs/RespostaQ2F.png",
    width: 85%,
  ),
  caption: [Sequência de pacotes ICMP _Echo Request_ enviados pela máquina de origem ordenados por endereço fonte.],
) <fig:respostaQ2f>

*f)* Após ordenar os pacotes pelo endereço IP fonte e filtrar pelas mensagens ICMP enviadas pela máquina de origem (`172.26.156.27`) com destino a `193.136.9.240` (@fig:respostaQ2f), verifica-se que os únicos campos do cabeçalho IPv4 que variam de pacote para pacote são:

#pad(left: 2em)[
  1. Identification: Varia a cada novo pacote enviado, pois o sistema operativo atribui um identificador único a cada datagrama IP gerado para permitir a sua identificação individual (e eventual remontagem em caso de fragmentação).

  2. Time to Live (TTL): Aumenta progressivamente em grupos de três pacotes (`TTL=1`, `TTL=2`, `TTL=3`, etc.). Isto acontece porque o tráfego capturado corresponde a um _traceroute_, técnica que incrementa o TTL para descobrir sucessivamente cada _router_ intermédio ao longo da rota até ao destino.

  3. Header Checksum: Altera-se em todos os pacotes porque corresponde à soma de verificação de erros do cabeçalho IPv4; como os campos _Identification_ e TTL mudam a cada envio, o _checksum_ é recalculado de cada vez.
]

Todos os restantes campos do cabeçalho IPv4 (como Version, Header Length, Total Length, Flags, Fragment Offset, Protocol, Source Address e Destination Address) mantêm-se constantes ao longo de toda a sequência.


#figure(
  image(
    "/imgs/RespostaQ2G.png",
    width: 85%,
  ),
  caption: [Detalhe do cabeçalho IPv4 da resposta ICMP _Time-to-live exceeded_ enviada pelo 1.º salto (`172.26.254.254`).],
) <fig:respostaQ2g1>

#figure(
  image(
    "/imgs/RespostaQ2g.png",
    width: 85%,
  ),
  caption: [Detalhe do cabeçalho IPv4 da resposta ICMP _Time-to-live exceeded_ enviada pelo 2.º salto (`172.16.1.12`).],
) <fig:respostaQ2g2>


#figure(
  image(
    "/imgs/RespostaQ2gg.png",
    width: 85%,
  ),
  caption: [Detalhe do cabeçalho IPv4 da resposta ICMP _Time-to-live exceeded_ enviada pelo 3.º salto (`172.16.115.252`).],
) <fig:respostaQ2g3>

*g)*

*i.* Analisando os cabeçalhos IPv4 das mensagens `Time-to-live exceeded` devolvidas pelos vários _routers_ intermédios (`#3339` a `#3347`), ilustradas nas @fig:respostaQ2g1, @fig:respostaQ2g2 e @fig:respostaQ2g3, verifica-se que o valor do campo TTL não permanece constante para todas as respostas:
- 1.º salto (`172.26.254.254`, pacotes `#3339` a `#3341`): TTL = `254`
- 2.º salto (`172.16.1.12`, pacotes `#3342` a `#3344`): TTL = `253`
- 3.º salto (`172.16.115.252`, pacotes `#3345` a `#3347`): TTL = `253`

Os equipamentos de rede envolvidos iniciam as suas respostas ICMP com um TTL predefinido de `255`, mas esse valor vai sendo decrementado em 1 unidade por cada _router_ de Camada 3 que a resposta atravessa no caminho de regresso até ao nosso computador. O 1.º _router_ chega com `254` (sofrendo 1 decremento), enquanto o 2.º e o 3.º _routers_ chegam ambos com `253` (sofrendo 2 decrementos no regresso — o que indica que ambos atravessam o mesmo número de _routers_ de Camada 3 para voltar ao nosso _host_, operando o equipamento intermédio entre eles em Camada 2/MPLS transparente ao IP ou seguindo uma rota de retorno com o mesmo número de saltos).

*ii.* Porque a mensagem de erro _ICMP Time-to-live exceeded_ é um novo datagrama IP gerado pelo _router_ intermédio com o objetivo de garantir que o aviso de erro consegue regressar com sucesso até ao equipamento de origem (`172.26.156.27`). Se o _router_ enviasse essa resposta com um TTL baixo (como `1` ou `2`), o pacote de erro expiraria a meio do caminho de regresso antes de alcançar o nosso computador, fazendo com que a origem nunca chegasse a receber a notificação do _traceroute_.

*h)*

*i.* A rota até ao servidor `marco.uminho.pt` (`193.136.9.240`) tem 27 saltos e divide-se em três fases principais:

#pad(left: 2em)[
  1. EUA (Saltos 1 a 10): O tráfego sai da rede do fornecedor *cloud* nos Estados Unidos (Akamai/Linode) e segue pelo operador internacional Cogent com tempos de resposta muito baixos (abaixo de `15 ms`).

  2. Travessia do Atlântico e chegada à Europa (Saltos 11 a 17): Entre o salto 10 (EUA, `6.1 ms`) e o salto 11 (Espanha, `78.9 ms`) dá-se a travessia do Oceano Atlântico por cabo submarino, que é o ponto mais marcante da rota devido ao aumento imediato de cerca de `73 ms` na latência. Depois passa por Madrid e entra na rede académica europeia GÉANT em Lisboa.

  3. Portugal e UMinho (Saltos 18 a 27): O tráfego entra na rede nacional FCCN (Lisboa e Porto), passa pela _firewall_ da Universidade do Minho (salto 23) e chega finalmente ao servidor `marco.uminho.pt` no salto 27 com um tempo médio total de `98.0 ms`.
]

*ii.* Não existe qualquer congestionamento nem falha de rede. Os tempos de resposta mantêm-se estáveis ao longo de todo o percurso — a única subida acentuada acontece no salto 11 (`78.9 ms`), o que é perfeitamente normal por causa da longa distância física atravessada no Oceano Atlântico.

Quanto aos saltos que mostram `100% No reply` (saltos 8, 22, 24, 25 e 26), não representam perdas reais de pacotes, pois os dados continuam a passar e chegam sem erros ao destino final (`0%` de perda no salto 27). Isso acontece apenas porque esses _routers_ e _firewalls _(especialmente dentro da rede da UMinho) estão configurados por motivos de segurança para bloquear respostas ICMP para o exterior.

=== Pergunta 3
Pretende-se agora analisar a fragmentação de pacotes IP. Capture com o  Wireshark o tráfego gerado pelo comando `ping <opção> SIZE marco.uminho.pt`,  onde a opção `–l` (Windows) ou `–s` (Linux, Mac) define o número de bytes enviados  no campo de dados do pacote ICMP, e $"SIZE" = 6100+"NG"$, sendo NG o número do  grupo. Observe o tráfego capturado.

#v(0.5em)
*a.* Localize a primeira mensagem ICMP. *i)* Porque é que houve necessidade  de fragmentar o pacote inicial? *ii)* Em que equipamento da rede ocorreu  essa fragmentação?

*b.* Imprima o primeiro fragmento do datagrama IP. *i)* Que informação no  cabeçalho indica que o datagrama foi fragmentado? *ii)* Que informação  no cabeçalho IP indica que se trata do primeiro fragmento? *iii)* Qual é o  tamanho deste fragmento?

*c.* Imprima o segundo fragmento do datagrama IP original. Que informação  do cabeçalho IP indica que não se trata do primeiro fragmento? Há mais  fragmentos? O que nos permite afirmar isso?

*d.* Indique os campos que mudam no cabeçalho IP entre os diferentes  fragmentos, e explique a forma como essa informação permite  reconstruir o datagrama original.

*e.* Como se deteta o último fragmento correspondente ao datagrama  original? Estabeleça um filtro no Wireshark que permita listar o último  fragmento do primeiro datagrama IP segmentado. (Sugestão: na caixa do  display filter escreva ip. e vá completando a expressão com as sugestões  apresentadas pelo Wireshark. Use os operadores ==, !, >, <, ||, &&).

*f.*  Identifique o equipamento onde o datagrama IP original é reconstruído a  partir dos fragmentos. A reconstrução poderia ter ocorrido noutro  equipamento diferente do identificado? Porquê?

*g.* Por que razão apenas o primeiro fragmento de cada pacote é identificado  como sendo um pacote ICMP?

*h.* Sabendo que a opção -f (Windows), -M do (Linux) ou –D (Mac) ativa a  flag “Don’t Fragment” (DF) no cabeçalho do IPv4, usando ping \<opção  DF\> \<opção pkt_size\> SIZE marco.uminho.pt, (opção pkt_size  = –l  (Windows) ou –s (Linux, Mac)) (e.g., no Linux: ping –M do –s SIZE  marco.uminho.pt), determine o valor máximo de SIZE sem que ocorra  fragmentação do pacote? Justifique o valor obtido, relacionando-o com o  MTU (Maximum Transmission Unit) da rede.

==== Resposta:

*a)* Ao localizar a primeira mensagem ICMP capturada no Wireshark (pacote n.º 1672, correspondente ao primeiro _Echo (ping) request_ enviado da máquina `172.26.156.27` para o servidor `193.136.9.240`), verifica-se que o datagrama IP remontado tem um tamanho total de 6129 bytes (resultante dos $6100 + 21 = 6121$ bytes de dados do _ping_ somados aos 8 bytes do cabeçalho ICMP, mais os 20 bytes do cabeçalho IPv4, totalizando $6121 + 8 + 20 = 6149$ bytes de camada de rede, sendo o último fragmento de 243 bytes).

*i.* Porque o tamanho total do datagrama IP gerado pelo comando `ping` ultrapassa largamente o MTU (Maximum Transmission Unit) da rede física subjacente (tipicamente 1500 bytes nas redes Ethernet). Como a camada de ligação de dados não consegue transmitir numa única trama um pacote maior do que o seu MTU, o protocolo IPv4 teve de dividir o datagrama original em vários fragmentos menores para que pudessem circular na rede.

*ii.* A fragmentação ocorreu logo no próprio equipamento de origem (o computador que executou o comando `ping`, com o endereço IP `172.26.156.27`). Como a captura do Wireshark foi realizada diretamente na interface de rede da máquina emissora e os pacotes já saem divididos em fragmentos antes mesmo de chegarem ao primeiro _router_ (_default gateway_), confirma-se que foi a pilha protocolar do próprio _host_ de origem a fragmentar o datagrama.

*b)*

#figure(
  image(
    "/imgs/RespostaQ3B.png",
    width: 85%,
  ),
  caption: [Cabeçalho IPv4 do primeiro fragmento (`#1668`) do datagrama ICMP enviado para `marco.uminho.pt`.],
) <fig:respostaQ3b>

*i.* Como se vê na @fig:respostaQ3b, a presença da _flag_ MF (_More Fragments_) ativa a `1` (`Flags: 0x1, More fragments`), o que indica ao recetor que este pacote faz parte de uma sequência fragmentada e que existem mais fragmentos a seguir a este.

*ii.* O campo Fragment Offset com o valor `0` (`Fragment Offset: 0`). Como o deslocamento (_offset_) mede a posição dos dados deste fragmento relativamente ao início do datagrama original, o valor zero confirma que transporta os primeiros bytes da mensagem e que é, portanto, o primeiro fragmento.

*iii.* Ao nível da camada de rede (IPv4), o fragmento tem 1500 bytes de tamanho total (`Total Length: 1500`), compostos por 20 bytes de cabeçalho IPv4 (`Header Length: 20 bytes`) e 1480 bytes de dados (_payload_). Ao nível da camada física/ligação (trama Ethernet capturada), ocupa 1514 bytes no total (somando os 14 bytes do cabeçalho Ethernet II).

*c)*

#figure(
  image(
    "/imgs/RespostaQ3C.png",
    width: 85%,
  ),
  caption: [Cabeçalho IPv4 do segundo fragmento (`#1669`) do datagrama IP original.],
) <fig:respostaQ3c>

De acordo com a captura apresentada na @fig:respostaQ3c, o campo Fragment Offset apresenta um valor diferente de zero — concretamente `1480` (`Fragment Offset: 1480`). Este valor indica que os dados transportados neste pacote começam exatamente após os primeiros 1480 bytes de dados enviados no primeiro fragmento.

Podemos afirmar que existem mais fragmentos porque a flag MF (More Fragments) continua ativa a `1` (`Flags: 0x1, More fragments`), sinalizando que este ainda não é o último bloco do datagrama original e que o equipamento de destino deve continuar à espera de fragmentos subsequentes.

*d)* Ao comparar os cabeçalhos IPv4 dos vários fragmentos pertencentes ao mesmo datagrama (`Identification: 0x75e8`), verifica-se que alteram apenas quatro campos:

1. Fragment Offset: Muda sequencialmente (`0` no 1.º fragmento, `1480` no 2.º, `2960` no 3.º, `4440` no 4.º e `5920` no 5.º e último fragmento).
2. Flags (More Fragments - MF): Mantém-se a `1` (`0x1`) em todos os fragmentos intermédios e passa para `0` (`0x0`) apenas no último fragmento (`#1672`).
3. Total Length: É de `1500` bytes nos primeiros quatro fragmentos e muda para `229` bytes no último fragmento (que transporta apenas os dados restantes).
4. Header Checksum: É recalculado em cada fragmento (`0xcb8a`, `0xcad1`, ..., `0xed9d`) porque os campos acima sofrem alterações.

Como esta informação permite reconstruir o datagrama original:

- Agrupamento: O equipamento de destino utiliza primeiro os campos constantes (Identification, Source Address, Destination Address e Protocol) para saber que todos estes fragmentos pertencem exatamente ao mesmo datagrama original.

- Ordenação dos dados: Com base no valor do Fragment Offset, o destino sabe a posição exata (em bytes) onde cada bloco de dados deve ser encaixado na memória, garantindo a ordem correta mesmo que os fragmentos cheguem fora de sequência pela rede.

- Deteção do fim da mensagem: Quando recebe o fragmento que tem a flag MF a `0` e soma o respetivo Fragment Offset ao tamanho dos seus dados (`Total Length - 20`), o destino conhece o tamanho total exato do datagrama e confirma que já recebeu todos os pedaços para remontar o pacote completo.

*e)* Como se deteta o último fragmento:
O último fragmento de um datagrama IP segmentado é identificado pela combinação de duas condições no cabeçalho IPv4:
1. A flag MF (More Fragments) encontra-se a `0` (desativada), indicando que já não existem mais fragmentos a seguir.
2. O campo Fragment Offset apresenta um valor maior que `0` (o que o distingue de um pacote normal que nunca chegou a ser fragmentado, o qual também tem `MF = 0`, mas tem `Fragment Offset = 0`).

Filtro no Wireshark para listar o último fragmento do primeiro datagrama:
Para isolar especificamente o último fragmento do primeiro datagrama enviado (`Identification: 0x75e8`), aplica-se a seguinte expressão na barra de display filter:
`ip.id == 0x75e8 && ip.flags.mf == 0 && ip.frag_offset > 0`

f) Equipamento onde ocorre a reconstrução:
O datagrama IP original é reconstruído exclusivamente no equipamento de destino final — neste caso, no servidor `marco.uminho.pt` (com o endereço IP `193.136.9.240`), para os pedidos (_Echo request_), e no computador de origem (`172.26.156.27`), para as respetivas respostas (_Echo reply_).

A reconstrução poderia ter ocorrido noutro equipamento diferente? Porquê?
Não, não poderia ter ocorrido em nenhum equipamento intermédio (como _routers_ ou _switches_). Na arquitetura da Internet (protocolo IPv4), os _routers_ ao longo do percurso apenas encaminham cada fragmento de forma independente, com base no seu cabeçalho IP, sem os reter nem remontar. Isto acontece por três razões principais:
1. Independência de rotas: Os fragmentos de um mesmo datagrama podem seguir caminhos diferentes pela rede até ao destino, pelo que um *router* intermédio pode nem sequer receber todos os fragmentos.
2. Desempenho e memória: Exigir que os _routers_ armazenem fragmentos em buffer e aguardem pela chegada de todos para os remontar consumiria demasiada memória e processamento, introduzindo atrasos elevados no encaminhamento do tráfego.
3. Possibilidade de nova fragmentação: Se um fragmento atravessar posteriormente uma ligação com um MTU ainda mais pequeno, pode voltar a ser subdividido sem necessidade de ter sido remontado antes.

g) Quando um datagrama IP é fragmentado, o cabeçalho de nível superior — neste caso, o cabeçalho ICMP (8 bytes, que contém o tipo de mensagem Echo Request/Reply, o código, o _checksum_, o identificador e o número de sequência) — não é duplicado em todos os fragmentos.

Esse cabeçalho encontra-se encapsulado apenas no início dos dados do primeiro fragmento (`Fragment Offset: 0`). Os restantes fragmentos transportam exclusivamente a continuação dos dados (*payload* da mensagem _ping_) precedidos apenas por um novo cabeçalho IPv4.

Assim, ao inspecionar cada fragmento individualmente na rede:

- O primeiro fragmento contém logo a seguir ao cabeçalho IPv4 os 8 bytes do cabeçalho ICMP, permitindo aos analisadores de protocolos (como o Wireshark, quando a remontagem de IPv4 está desativada) identificá-lo e descodificá-lo como um pacote ICMP.

- Os fragmentos seguintes (`Fragment Offset > 0`), apesar de manterem o campo `Protocol: ICMP (1)` no cabeçalho IPv4, transportam apenas bytes de dados brutos sem qualquer cabeçalho ICMP no início, sendo por isso apresentados simplesmente como fragmentos IPv4 (Fragmented IP protocol).

h) Executando o comando `ping -M do -s SIZE marco.uminho.pt` no terminal, verifica-se que o valor máximo de `SIZE` que permite obter resposta sem ocorrer fragmentação é `1472` bytes. Se tentarmos enviar um pacote com `SIZE = 1473`, o sistema operativo rejeita o envio com a mensagem de erro `ping: local error: message too long, mtu=1500`.

Justificação e relação com o MTU da rede:
O MTU (Maximum Transmission Unit) da rede Ethernet utilizada é de 1500 bytes, o que representa o tamanho máximo total (em bytes) que um datagrama IPv4 pode ter para ser encapsulado e transmitido numa única trama de camada de ligação sem ser dividido.

Como o datagrama IPv4 tem de transportar os cabeçalhos protocolares juntamente com os dados do utilizador (`SIZE`), temos de descontar o espaço ocupado por esses cabeçalhos ao MTU total:
- Cabeçalho IPv4: 20 bytes (sem opções adicionais)
- Cabeçalho ICMP: 8 bytes
- Overhead total dos cabeçalhos: $20 + 8 = 28 "bytes"$

Subtraindo esses 28 bytes ao MTU da rede, obtemos o limite máximo para o campo de dados do pacote ICMP (`SIZE`):

$ "SIZE"_"máx" = "MTU" - ("Cabeçalho IPv4" + "Cabeçalho ICMP") = 1500 - (20 + 8) = 1472 "bytes" $

Assim, com `SIZE = 1472`, o datagrama IPv4 fica exatamente com $1472 + 8 + 20 = 1500 "bytes"$, coincidindo com o MTU máximo da rede e evitando a fragmentação.

= Endereçamento e Encamninhamento IP
== Atribuição de endereços
=== Pergunta 1
Atribua um conjunto de *endereços IP classe B válidos* (públicos) aos diversos  sistemas da SCR, devendo o seu nº de grupo estar presente *no segundo octeto*  da componente de rede. Use máscaras (prefixos) de rede que respeitem a divisão  clássica de endereçamento por classes (ver a tabela em anexo). #underline[O  endereçamento entre os routers deve manter-se inalterado.]
#v(0.5em)
*a)* Apresente uma imagem com o esquema de endereçamento usado na  rede da SCR. Teste a conetividade e #underline[*chame o docente*] para demonstrar a  correta conectividade atingida.

*b)* Escolha um endereço IP atribuido a uma interface de rede e, recorrendo  ao operador lógico AND, explique como a máscara de rede permite  identificar as suas componentes de rede e de _host_?

*c)* Faria sentido o CORE atribuir um endereço IP aos _switches_? Justifique.

==== Resposta:

*a)* Para cumprir os requisitos pedidos, foram atribuídas quatro redes públicas distintas de Classe B (com a máscara clássica `/16` ou `255.255.0.0`), mantendo o número do grupo (`21`) fixo no segundo octeto e preservando o endereçamento interno original (`10.0.x.0/24`) entre os routers:

- Rede do _router_ `n5` / Switch `n1` (`129.21.0.0/16`): Interface do router `n5` com o endereço `129.21.0.1/16`, computador `n8` com `129.21.0.3/16` e computador `n9` com `129.21.0.2/16`.

- Rede do _router_ `n3` (`130.21.0.0/16`): Interface do router `n3` com o endereço `130.21.0.1/16` e computador `n10` com `130.21.0.2/16`.

- Rede do _router_ `n4` (`131.21.0.0/16`): Interface do router `n4` com o endereço `131.21.0.1/16` e terminal `MAQUINA` com `131.21.0.42/16`.

- Rede do _router_ `n6` (`132.21.0.0/16`): Interface do router `n6` com o endereço `132.21.0.1/16` e computador `n11` com `132.21.0.9/16`.

#figure(
  image("/imgs/SubNeting.jpg", width: 85%),
  caption: [Esquema de endereçamento IPv4 de Classe B (`/16`) atribuído aos sistemas da SCR no CORE.],
) <fig:SubNetting>

*b)* Escolhendo, por exemplo, o endereço atribuído ao computador `n8` (`129.21.0.3`) com a máscara de Classe B `255.255.0.0` (`/16`), podemos separar a parte que identifica a rede da parte que identifica o equipamento (_host_) convertendo ambos os valores para binário e aplicando a operação lógica AND bit a bit (onde o resultado só é `1` se ambos os bits forem `1`):

- Endereço IP (`129.21.0.3`): `10000001 . 00010101 . 00000000 . 00000011`

- Máscara de Rede (`255.255.0.0`): `11111111 . 11111111 . 00000000 . 00000000`

- Resultado (IP AND Máscara): `10000001 . 00010101 . 00000000 . 00000000` --> `129.21.0.0`

Como a máscara permite identificar cada componente:

- Componente de Rede: Os bits a `1` na máscara (os primeiros 16 bits) preservam exatamente os bits originais do endereço IP durante a operação AND. Isto revela que o endereço pertence à rede `129.21.0.0`.

- Componente de _Host_: Os bits a `0` na máscara (os últimos 16 bits) anulam a parte final do endereço IP na operação AND, indicando quais são os bits reservados para identificar o equipamento dentro dessa rede — neste caso, `0.3` (que corresponde ao _host_ número 3 da rede `129.21.0.0`).

*c)* Não, não faria sentido. Um _switch_ tradicional opera na Camada 2 (Ligação de Dados) do modelo OSI e encaminha tramas (_frames_) com base nos endereços físicos (MAC) das placas de rede, sendo completamente transparente ao endereçamento lógico de Camada 3 (IP).

Como os _switches_ no CORE atuam apenas como concentradores para interligar os terminais (`n8` e `n9`) ao _router_ (`n5`) dentro da mesma rede local, não participam no encaminhamento de pacotes entre redes distintas nem precisam de um endereço IP para cumprir a sua função de comutação. (A única exceção na prática real seria em _switches_ geríveis que precisassem de um IP apenas para administração remota, o que não se aplica ao encaminhamento de tráfego na topologia).

== Definição de Sub-redes
=== Pergunta 1
Considere que dispõe apenas do endereço de rede que atribuiu anteriormente ao  departamento A para definir, por _subnetting_, um novo esquema de  endereçamento para as redes de todos os departamentos da SCR. Atribua  endereços às interfaces das subredes, reservando pelo menos cinco subredes  para uso futuro. Assuma que todos os endereços das sub-redes são usáveis.
#v(0.5em)
*a)* Apresente uma imagem que mostre claramente o esquema de  endereçamento de subredes adotado. Deve justificar as opções tomadas.

*b)* Qual a máscara de rede que usou (em formato CIDR, decimal e binário)?  Quantos _hosts_ IP pode interligar no máximo em cada departamento?  Quantos endereços de sub-rede ficam disponíveis para uso futuro?  Justifique.

*c)* Indique a gama de endereços IP disponíveis para cada departamento,  tendo em atenção os endereços reservados.

*d)* Garanta e verifique que a conectividade IP entre os vários  departamentos é mantida. Explique como procedeu e chame o docente  para demonstrar a correta conetividade atingida.

==== Resposta:

a) Partindo da rede base de Classe B `129.21.0.0/16`, optou-se por pedir emprestados 5 _bits_ à parte de _host_, passando assim para o prefixo `/21`.

Justificação das opções tomadas:

1. Necessidade de sub-redes: A topologia da SCR precisa de 4 sub-redes para os departamentos atuais (ligados aos _routers_ `n5`, `n3`, `n6` e `n4`) e de uma reserva de pelo menos 5 sub-redes para crescimento futuro. Isto significa que precisamos de, no mínimo, 9 sub-redes ($4 + 5 = 9$).

2. Escolha dos bits: Utilizar apenas 3 bits daria 8 sub-redes ($2^3 = 8$), o que não chega. Usar 4 _bits_ daria 16 sub-redes ($2^4 = 16$), que já serviria, mas deixaria pouca margem. Ao escolher 5 _bits_, obtemos 32 sub-redes ($2^5 = 32$), garantindo bastante folga para o futuro sem comprometer o número de equipamentos por departamento.

3. Salto entre sub-redes: Com a máscara `/21`, ocupamos 5 bits do terceiro octeto para identificar a sub-rede e deixamos os restantes 3 _bits_ para os _hosts_. Na prática, isto cria blocos com um incremento de 8 no terceiro octeto ($2^3 = 8$), originando as redes `129.21.0.0`, `129.21.8.0`, `129.21.16.0`, `129.21.24.0`, e assim sucessivamente.

#figure(
  image(
    "/imgs/TopologiaN.jpg",
    width: 85%,
  ),
  caption: [Topologia da rede da SCR com o esquema de endereçamento por sub-redes (/21) configurado no CORE.],
) <fig:topologia-subredes>

A topologia apresentada na @fig:topologia-subredes documenta a configuração de endereçamento no simulador CORE. Os endereços visíveis correspondem às quatro sub-redes atribuídas aos departamentos.

*b)*
- Máscara de rede utilizada:
  - CIDR: `/21`
  - Decimal: `255.255.248.0`
  - Binário: `11111111.11111111.11111000.00000000`

- Número máximo de _hosts IP_ por departamento:
  - Com o prefixo `/21`, restam 11 bits para endereçar equipamentos ($32 - 21 = 11$), o que dá um total de 2048 endereços por sub-rede ($2^11 = 2048$).
  - Retirando o primeiro endereço (reservado para identificar a rede) e o último (reservado para _broadcast_), cada departamento consegue interligar no máximo 2046 _hosts_ ($2^11 - 2$).

- *Sub-redes disponíveis para uso futuro:*
  - Assumindo que todas as sub-redes criadas podem ser utilizadas (incluindo a primeira e a última), temos 32 sub-redes no total ($2^5 = 32$).
  - Como já atribuímos 4 sub-redes aos departamentos existentes (`129.21.0.0/21`, `129.21.8.0/21`, `129.21.16.0/21` e `129.21.24.0/21`), sobram 28 sub-redes livres ($32 - 4 = 28$) para expansões futuras.

*c)* Tendo em conta que, em cada sub-rede, o primeiro endereço está reservado para identificar a própria rede e o último serve como endereço de _broadcast_, os intervalos de endereços IP utilizáveis pelos equipamentos de cada departamento ficam distribuídos da seguinte maneira:

- Departamento A (ligado aos _routers_ `n5` e `n1`): Utiliza a sub-rede `129.21.0.0/21`. A gama de endereços IP disponíveis para os equipamentos vai de `129.21.0.1` a `129.21.7.254`, estando o endereço `129.21.7.255` reservado para _broadcast_. Na topologia configurada no CORE, o IP `129.21.0.1` foi atribuído à interface do _router_ `n5`, enquanto os endereços `129.21.0.2` e `129.21.0.3` foram atribuídos aos computadores `n8` e `n9`, respetivamente.

- Departamento B (ligado ao _router_ `n4`): Utiliza a sub-rede `129.21.8.0/21`. Os endereços IP utilizáveis situam-se entre `129.21.8.1` e `129.21.15.254`, sendo o `129.21.15.255` o endereço de _broadcast_. Na topologia, o _router_ `n4` ficou com o endereço `129.21.8.1` e o terminal (`MAQUINA`) com o endereço `129.21.8.2`.

- Departamento C (ligado ao _router_ `n3`): Utiliza a sub-rede `129.21.16.0/21`. A gama disponível para atribuição aos equipamentos vai de `129.21.16.1` a `129.21.23.254`, ficando o `129.21.23.255` reservado para _broadcast_. No simulador, o _router_ `n3` recebeu o endereço `129.21.16.1` e o computador `n10` o endereço `129.21.16.2`.

- Departamento D (ligado ao _router_ `n6`): Utiliza a sub-rede `129.21.24.0/21`. Os endereços IP disponíveis vão de `129.21.24.1` a `129.21.31.254`, com o endereço `129.21.31.255` reservado para _broadcast_. Na topologia, o _router_ `n6` utiliza o endereço `129.21.24.1` e o computador `n11` o endereço `129.21.24.2`.

- Sub-redes reservadas para uso futuro: As restantes 28 sub-redes, que vão desde o bloco `129.21.32.0/21` até ao bloco `129.21.248.0/21` (disponibilizando endereços utilizáveis entre `129.21.32.1` e `129.21.255.254`, respeitando os respetivos endereços de rede e de _broadcast_ de cada bloco), ficam livres para futuras expansões da rede da SCR.

== Encaminhamento IP
=== Pergunta 1
Para o _router_ $R_A$ e o servidor do departamento A, execute o comando `netstat –rn`  para consultar a tabela de encaminhamento unicast (IPv4). Inclua no seu  relatório as tabelas de encaminhamento obtidas. Se necessário, consulte o  manual (`man route`) para esclarecer os detalhes sobre as tabelas de  encaminhamento.

*i.* Considere que ao _router_ $R_A$ chega um pacote IP proveniente do  _host_ dum outro departamento (à sua escolha) e destinado ao  servidor. Descreva detalhadamente como esse _router_ encaminha  o pacote usando a sua tabela de encaminhamento.

*ii.* Considere que o servidor envia um pacote de resposta ao _host_  acima referido. Descreva detalhadamente como o servidor usa a  sua tabela de encaminhamento para enviar esse pacote de dados.

==== Resposta

#figure(
  image("/imgs/netstatn5.png", width: 85%),
  caption: [Tabela de encaminhamento IPv4 (`netstat -rn`) no router `n5` ($R_A$) e processos ativos (`ps -ax`).],
) <fig:tabela-encaminhamento-ra>


#figure(
  image("/imgs/netstatn8.png", width: 85%),
  caption: [Tabela de encaminhamento IPv4 (`netstat -rn`) no host/servidor `n8` (`129.21.0.2/21`) do Departamento A.],
) <fig:tabela-encaminhamento-servidor-a>

Nas @fig:tabela-encaminhamento-ra e @fig:tabela-encaminhamento-servidor-a apresentam-se as tabelas de encaminhamento obtidas com `netstat -rn` para o router `n5` ($R_A$) e para o servidor/host `n8` (`129.21.0.2/21`) do Departamento A:

- No router `n5` ($R_A$, @fig:tabela-encaminhamento-ra): apresenta as redes internas `10.0.x.0/24` (diretamente ligadas com _flag_ `U` ou alcançáveis via _gateway_ com _flags_ `UG`) e as subredes dos departamentos com máscara `255.255.248.0` (`/21`), nomeadamente `129.21.0.0` diretamente ligada em `eth3` (`U`), `129.21.8.0` via `10.0.2.2` em `eth2` (`UG`), `129.21.16.0` via `10.0.1.2` em `eth1` (`UG`) e `129.21.24.0` via `10.0.1.2` em `eth1` (`UG`).
- No host `n8` (@fig:tabela-encaminhamento-servidor-a): apresenta a subrede local `129.21.0.0` com `Genmask 255.255.248.0` e `Gateway 0.0.0.0` (`Flags U`, `Iface eth0`), bem como a rota por defeito `0.0.0.0` apontada para `Gateway 129.21.0.1` (`Flags UG`, `Iface eth0`).

*i.* Encaminhamento no router `n5` ($R_A$) de um pacote proveniente de um _host_ de outro departamento (por exemplo, `n10` em `129.21.16.2`) destinado a `n8` (`129.21.0.2`):
1. $R_A$ recebe o pacote na interface correspondente, lê o endereço IP de destino (`129.21.0.2`) e avalia as entradas da sua tabela de encaminhamento (@fig:tabela-encaminhamento-ra) aplicando a correspondência de prefixo mais longo (_longest prefix match_).
2. A operação `(129.21.0.2 AND 255.255.248.0)` resulta em `129.21.0.0`, coincidindo com a entrada `129.21.0.0` (`Genmask 255.255.248.0`, `Gateway 0.0.0.0`, `Flags U`, `Iface eth3`).
3. Como o _gateway_ é `0.0.0.0`, o destino encontra-se diretamente ligado à rede local associada à interface `eth3`. O _router_ decrementa o `TTL` em 1, recalcula o _checksum_ do cabeçalho IPv4 e envia a trama Ethernet pela interface `eth3` (através do _switch_ `n1`) até `n8`.

*ii.* Envio do pacote de resposta pelo servidor (`n8`, `129.21.0.2`) para `n10` (`129.21.16.2`):
1. O servidor `n8` verifica primeiro se o destino `129.21.16.2` pertence à sua subrede local (`129.21.0.0/21`) consultando a sua tabela de encaminhamento (@fig:tabela-encaminhamento-servidor-a).
2. Como `(129.21.16.2 AND 255.255.248.0) = 129.21.16.0 != 129.21.0.0`, não há correspondência direta com a rede local.
3. O pacote é então encaminhado pela rota por defeito (`Destination 0.0.0.0`, `Genmask 0.0.0.0`, `Gateway 129.21.0.1`, `Flags UG`, `Iface eth0`), enviando a trama para o _default gateway_ (`129.21.0.1`, interface do _router_ `n5`) pela interface `eth0`.


=== Pergunta 2
Diga, justificando, se na rede está a ser usado encaminhamento estático ou  dinâmico (e.g., baseado no protocolo OSPF - _Open Shortest Path First_). (Sugestão:  analise os processos que estão a correr em cada sistema (_hosts_, _routers_) usando,  por exemplo, o comando `ps -ax`).

==== Resposta

#figure(
  image("/imgs/psauxn5.png", width: 85%),
  caption: [Processos ativos (`ps -ax`) no host `n8` sem daemons de encaminhamento dinâmico.],
)<fig:processos-host-n8>

Na rede está a ser utilizado *encaminhamento dinâmico* baseado no protocolo OSPF (_Open Shortest Path First_), sem prejuízo de alterações pontuais de rotas estáticas feitas manualmente durante os testes.

- Nos _routers_ (como `n5`, visível na @fig:tabela-encaminhamento-ra), o comando `ps -ax` mostra os processos `/usr/local/sbin/zebra -d`, `/usr/local/sbin/ospf6d -d` e `/usr/local/sbin/ospfd -d` em execução, responsáveis pela troca de informação de encaminhamento e pelo cálculo automático das rotas na tabela IPv4.
- Nos _hosts_ finais (como `n8`, na @fig:processos-host-n8), não correm processos `ospfd` nem `zebra`, aparecendo apenas os processos base (`vnoded`, `/bin/bash` e `ps -ax`), pois os _hosts_ dependem da sua subrede local e da rota por defeito (`0.0.0.0`).

=== Pergunta 3
Escolha um PC da rede que esteja o mais distante possível em termos de saltos  (_hops_) do servidor. Recorrendo ao comando `traceroute –I`, responda às  seguintes questões:

*i.* A rota das mensagens ICMP echo reply é a mesma, mas em  sentido inverso, da rota das mensagens ICMP echo request  trocadas entre esse PC e o servidor? Justifique. (Sugestão: trace a  rota do servidor para o PC selecionado, e vice-versa).

*ii.* Em caso afirmativo à resposta anterior, altere as tabelas de  encaminhamento dos sistemas de forma que as rotas dos pedidos  e das respostas sejam diferentes. Em caso negativo, altere as  tabelas de encaminhamento para que as rotas dos pedidos e das  respostas sejam iguais. (Use os comandos route add e route del  para alterar as tabelas de encaminhamento – consulte o man  route). Apresente as tabelas de encaminhamento alteradas e os  comandos usados para tal. Prove com o traceroute que se  alcançaram as rotas pretendidas.

==== Resposta

#figure(
  image("/imgs/tracen8.png", width: 85%),
  caption: [Execução de `traceroute -I 129.21.16.2` a partir de `n8` antes da alteração de rota.],
)<fig:traceroute-ida-n8-n10-inicial>

#figure(
  image("/imgs/tracen10.png", width: 85%),
  caption: [Execução de `traceroute -I 129.21.0.2` a partir de `n10` antes da alteração de rota.],
)<fig:traceroute-volta-n10-n8-inicial>

#figure(
  image("/imgs/del.png", width: 85%),
  caption: [Alteração da rota para `129.21.16.0/21` em `n5` com `route del` e `route add` (`gw 10.0.2.2`).],
)<fig:alteracao-rota-n5-asimetria>

#figure(
  image("/imgs/tracen82.png", width: 85%),
  caption: [`traceroute -I 129.21.16.2` a partir de `n8` após alterar a rota em `n5`.],
)<fig:traceroute-ida-n8-n10-alterado>

#figure(
  image("/imgs/tracen102.png", width: 85%),
  caption: [`traceroute -I 129.21.0.2` a partir de `n10` para comparação após a alteração.],
)<fig:traceroute-volta-n10-n8-alterado>

*i.* Selecionando o _host_ `n10` (`129.21.16.2`) relativamente ao servidor `n8` (`129.21.0.2`), verifica-se inicialmente que a rota de `n8` para `n10` (@fig:traceroute-ida-n8-n10-inicial) passa por `129.21.0.1` e `10.0.0.2` até `129.21.16.2`, enquanto o caminho de `n10` para `n8` (@fig:traceroute-volta-n10-n8-inicial) passa por `129.21.16.1` e `10.0.0.1` até `129.21.0.2` — correspondendo ao mesmo percurso em sentido inverso sob métricas OSPF simétricas.

*ii.* Para tornar as rotas diferentes entre os sentidos de ida e de regresso, alterou-se em `n5` a rota para `129.21.16.0/21` (@fig:alteracao-rota-n5-asimetria):

```bash
route del -net 129.21.16.0 netmask 255.255.248.0
route add -net 129.21.16.0 netmask 255.255.248.0 gw 10.0.2.2
netstat -rn
```
Após esta alteração, o `traceroute -I 129.21.16.2` a partir de `n8` (@fig:traceroute-ida-n8-n10-alterado) passa a seguir por `129.21.0.1` $->$ `10.0.2.2` $->$ `10.0.4.2` $->$ `10.0.0.2` $->$ `129.21.16.2,` enquanto o percurso inverso a partir de `n10` (@fig:traceroute-volta-n10-n8-alterado) segue por `129.21.16.1` $->$ `10.0.2.1` $->$ `129.21.0.2,` evidenciando percursos distintos entre os sentidos.

=== Pergunta 4
Por razões administrativas, admita que a rota por defeito (0.0.0.0 ou default) foi  retirada definitivamente da tabela de encaminhamento do servidor do  departamento A. Use o comando `route del` para o efeito.

*a)* Que implicações tem esta medida para os utilizadores que acedem ao  servidor? Justifique.

*b)* Adicione as rotas estáticas necessárias para restaurar a conectividade do  servidor com todos os sistemas internos da SCR, mas não com sistemas  externos (acessíveis através do _router_ $R_"ISP"$).

*i.* Apresente os comandos usados e as tabelas de encaminhamento  alteradas.

*ii.* Com o comando `ping`, teste a nova política de encaminhamento  garantindo que o servidor está acessível apenas para os sistemas  internos da SCR, mas não aos externos.

==== Resposta

#figure(
  image("/imgs/per4-1.png", width: 85%),
  caption: [Remoção da rota por defeito (`route del default`) em `n8` e verificação inicial da tabela de encaminhamento.],
)<fig:remocao-default-n8>

#figure(
  image("/imgs/perg4-2.png", width: 85%),
  caption: [Configuração de rotas internas em `n8` sem `default` e testes com `ping` para rede interna e externa.],
)<fig:rotas-internas-n8-ping>
*b)*

*i.* Com a rota `default` removida (@fig:remocao-default-n8), adicionaram-se rotas estáticas em `n8` (@fig:rotas-internas-n8-ping) apenas para as subredes internas dos restantes departamentos (`129.21.8.0/21`, `129.21.16.0/21` e `129.21.24.0/21`) apontando para o _gateway_ `129.21.0.1`, sem repor `0.0.0.0` nem adicionar rotas para destinos externos via $R_"ISP"$:

```bash
route del default
route add -net 129.21.8.0 netmask 255.255.248.0 gw 129.21.0.1
route add -net 129.21.16.0 netmask 255.255.248.0 gw 129.21.0.1
route add -net 129.21.24.0 netmask 255.255.248.0 gw 129.21.0.1
netstat -rn
```

*ii.* Na @fig:rotas-internas-n8-ping, o comando `ping -c 3 129.21.16.2` apresenta ´0% packet loss´ (conectividade interna mantida), enquanto `ping -c 3 193.136.9.240` devolve `ping: connect: Network is unreachable` (sem acesso a sistemas externos).

=== Pergunta 5
Altere a tabela de encaminhamento do $R_A$ por forma a passar pelo _router_ central  para chegar a qualquer departamento. Altera a tabela deste último de forma a  criar um _loop_ que impede a conectividade entre o departamento A e um  qualquer dos outros departamentos. Demonstre através do wireshark, traceroute  ou outros comandos que achar relevantes o impacto do problema criado.

==== Resposta

#figure(
  image("/imgs/perg5-1.png", width: 85%),
  caption: [Alteração da tabela de encaminhamento de `n5` ($R_A$) direcionando `129.21.16.0/21` para o router central (`10.0.1.2`).],
)<fig:rota-ra-via-central>

#figure(
  image("/imgs/perg5-2.png", width: 85%),
  caption: [Alteração no router central `n2` apontando `129.21.16.0/21` de volta para `10.0.1.1` (`n5`).],
)<fig:loop-router-central-n2>

#figure(
  image("/imgs/perg5-3.png", width: 85%),
  caption: [Teste com `traceroute -I 129.21.16.2` a partir de n8 evidenciando falhas/saltos interrompidos (`* * *`).],
)<fig:impacto-loop-traceroute-n8>

Em n5 ($R_A$), encaminhou-se a subrede `129.21.16.0/21` para o router central `n2` através de `10.0.1.2` (@fig:rota-ra-via-central), e no router central `n2` alterou-se a rota para `129.21.16.0/21` apontando de regresso para `10.0.1.1` (`n5`, @fig:loop-router-central-n2):

```bash
# Em n5 (R_A)
route add -net 129.21.16.0 netmask 255.255.248.0 gw 10.0.1.2

# Em n2 (router central)
route del -net 129.21.16.0 netmask 255.255.248.0
route add -net 129.21.16.0 netmask 255.255.248.0 gw 10.0.1.1
```

Ao executar `traceroute -I 129.21.16.2` a partir de `n8` (@fig:impacto-loop-traceroute-n8), surgem falhas de resposta (`* * *`) e perturbações no percurso esperado devido ao conflito entre as rotas estáticas introduzidas e a atualização dinâmica OSPF da rede.

=== Pergunta 6
Corrija o problema criado no _router_ central, evitando o loop. Apresente uma  solução de supernetting que no $R_A$ permita agregar as redes de dois dos outros  departamentos, mantendo o _router_ central como nó de trânsito no  encaminhamento para os mesmos (faça as alterações necessárias ao  endereçamento para tornar esta agregação possível). Apresente as alterações  efetuadas e chame o docente para demonstrar que a conetividade foi mantida.

==== Resposta










// = Anexo
//
// #figure(
//   image(
//     "/imgs/formato-icmp.png",
//     width: 85%,
//   ),
//   caption: [Formato geral da mensagem ICMP (_header size_ = 8 bytes)],
// ) <fig:formato-ICMP>
//
// #figure(
//   image(
//     "/imgs/endereco-ip.png",
//     width: 85%,
//   ),
//   caption: [Classes de endereço IP],
// ) <fig:endereco-ip>

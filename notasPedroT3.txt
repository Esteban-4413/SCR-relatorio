*(Nota: A análise das alíneas **a** até **e** refere-se à trama **#3323**, correspondente à primeira mensagem ICMP Echo Request capturada).*

### Questões 2

---

### **a. Qual é o endereço IP da interface ativa do seu computador?**

O endereço IPv4 atribuído à interface de rede ativa do computador de origem (`Source Address`) é **`172.26.156.27`**.

---

### **b. Qual é o valor do campo Protocolo? O que identifica?**

No cabeçalho *Internet Protocol Version 4*, o campo **Protocol** apresenta o valor decimal **`1`** (que corresponde a `0x01` em hexadecimal), indicado no Wireshark como `Protocol: ICMP (1)`. 

Este campo serve para **identificar qual é o protocolo da camada superior** cujos dados estão encapsulados no *payload* do datagrama IP — neste caso, indica ao equipamento de destino que deve entregar os dados recebidos ao módulo do protocolo **ICMP (*Internet Control Message Protocol*)**.

---

### **c. Quantos bytes tem o cabeçalho IPv4? Porque razão essa informação está presente no cabeçalho IP, ao contrário do cabeçalho MAC?**

O cabeçalho IPv4 tem **`20 bytes`** (`Header Length: 20 bytes (5)`).

Esta informação tem de estar explicitamente indicada no cabeçalho IP (através do campo *IHL - Internet Header Length*) porque **o tamanho do cabeçalho IPv4 é variável**: embora o tamanho base mínimo seja de 20 bytes, este pode crescer até 60 bytes caso sejam incluídas opções adicionais (*IP Options*). Assim, o recetor precisa de ler este campo para saber exatamente onde termina o cabeçalho IP e onde começam os dados (*payload*). 

Pelo contrário, no cabeçalho **MAC (Ethernet II)** essa informação é desnecessária porque **o cabeçalho Ethernet tem sempre um tamanho fixo de 14 bytes** (6 bytes para o MAC de destino, 6 bytes para o MAC de origem e 2 bytes para o campo *EtherType*), permitindo ao equipamento saber de antemão onde começam os dados sem precisar de um campo de comprimento de cabeçalho.

---

### **d. Quantos bytes tem o campo de dados (*payload*) do datagrama? Como se calcula o tamanho do *payload*?**

O campo de dados (*payload*) deste datagrama IPv4 tem **`40 bytes`**.

Para calcular o tamanho do *payload*, subtrai-se o tamanho do cabeçalho IPv4 (`Header Length`) ao tamanho total do datagrama (`Total Length`), ambos presentes no cabeçalho IP:

$$\text{Payload} = \text{Total Length} - \text{Header Length} = 60 - 20 = \mathbf{40\text{ bytes}}$$

---

### **e. O datagrama IP foi fragmentado? Justifique.**

**Não, o datagrama IP não foi fragmentado.** 

Podemos confirmar isso através da análise conjunta de dois indicadores no cabeçalho IPv4:
1. O campo **Fragment Offset** tem o valor **`0`**, indicando que os dados começam no início do datagrama original.
2. A *flag* **MF (*More Fragments*)** encontra-se desativada (**`0`**), o que confirma que não existem outros fragmentos a seguir a este (além de o tamanho total de `60 bytes` ser muito inferior ao MTU de `1500 bytes` da rede Ethernet).

---

### **f. Ordene os pacotes capturados de acordo com o endereço IP fonte, e analise a sequência de tráfego ICMP gerado a partir do endereço IP atribuído à interface da sua máquina. Para a sequência de mensagens ICMP enviadas pelo seu computador, indique que campos do cabeçalho IP variam de pacote para pacote.**

Após ordenar os pacotes pelo endereço IP fonte e filtrar pelas mensagens ICMP enviadas pela máquina de origem (`172.26.156.27`) com destino a `193.136.9.240`, verifica-se que os únicos campos do cabeçalho IPv4 que variam de pacote para pacote são:

1. **Identification:** Varia a cada novo pacote enviado, pois o sistema operativo atribui um identificador único a cada datagrama IP gerado para permitir a sua identificação individual (e eventual remontagem em caso de fragmentação).
2. **Time to Live (TTL):** Aumenta progressivamente em grupos de três pacotes (`TTL=1`, `TTL=2`, `TTL=3`, etc.). Isto acontece porque o tráfego capturado corresponde a um *traceroute*, técnica que incrementa o TTL para descobrir sucessivamente cada *router* intermédio ao longo da rota até ao destino.
3. **Header Checksum:** Altera-se em todos os pacotes porque corresponde à soma de verificação de erros do cabeçalho IPv4; como os campos *Identification* e *TTL* mudam a cada envio, o *checksum* é recalculado de cada vez.

Todos os restantes campos do cabeçalho IPv4 (como *Version*, *Header Length*, *Total Length*, *Flags*, *Fragment Offset*, *Protocol*, *Source Address* e *Destination Address*) mantêm-se constantes ao longo de toda a sequência.

---

### **g. Ordene o tráfego capturado por endereço destino e encontre a série de respostas ICMP *TTL exceeded* enviadas ao seu computador.**

* **i. Qual é o valor do campo TTL? Esse valor permanece constante para todas as mensagens de resposta ICMP *TTL exceeded* enviados ao seu *host*? Porquê?**

  Analisando os cabeçalhos IPv4 das mensagens `Time-to-live exceeded` devolvidas pelos vários *routers* intermédios (`#3339` a `#3347`), verifica-se que o valor do campo **TTL** **não permanece constante** para todas as respostas:
  * **1.º salto (`172.26.254.254`, pacotes `#3339` a `#3341`):** TTL = **`254`**
  * **2.º salto (`172.16.1.12`, pacotes `#3342` a `#3344`):** TTL = **`253`**
  * **3.º salto (`172.16.115.252`, pacotes `#3345` a `#3347`):** TTL = **`253`**

  **Porquê?** Os equipamentos de rede envolvidos iniciam as suas respostas ICMP com um TTL predefinido de **`255`**, mas esse valor vai sendo decrementado em 1 unidade por cada *router* de Camada 3 que a resposta atravessa no caminho de regresso até ao nosso computador. O 1.º *router* chega com `254` (sofrendo 1 decremento), enquanto o 2.º e o 3.º *routers* chegam ambos com `253` (sofrendo 2 decrementos no regresso — o que indica que ambos atravessam o mesmo número de *routers* de Camada 3 para voltar ao nosso *host*, operando o equipamento intermédio entre eles em Camada 2/MPLS transparente ao IP ou seguindo uma rota de retorno com o mesmo número de saltos).

* **ii. Porque razão as mensagens de resposta ICMP *TTL Exceeded* são sempre enviadas na origem com um valor TTL relativamente alto?**

  Porque a mensagem de erro *ICMP Time-to-live exceeded* é um novo datagrama IP gerado pelo *router* intermédio com o objetivo de **garantir que o aviso de erro consegue regressar com sucesso até ao equipamento de origem** (`172.26.156.27`). Se o *router* enviasse essa resposta com um TTL baixo (como `1` ou `2`), o pacote de erro expiraria a meio do caminho de regresso antes de alcançar o nosso computador, fazendo com que a origem nunca chegasse a receber a notificação do *traceroute*.

  ### **h. Num *browser* introduza a URL `https://traceroute-online.com`, para aceder ao serviço de *traceroute* alojado num servidor dos EUA. A partir daí faça *traceroute* para `marco.uminho.pt` e aguarde pelos resultados.**

* **i. Comente a rota obtida, destacando os aspetos que considera mais significativos.**

  A rota até ao servidor `marco.uminho.pt` (`193.136.9.240`) tem **27 saltos** e divide-se em três fases principais:
  1. **EUA (Saltos 1 a 10):** O tráfego sai da rede do fornecedor *cloud* nos Estados Unidos (Akamai/Linode) e segue pelo operador internacional Cogent com tempos de resposta muito baixos (abaixo de `15 ms`).
  2. **Travessia do Atlântico e chegada à Europa (Saltos 11 a 17):** Entre o salto 10 (EUA, `6.1 ms`) e o salto 11 (Espanha, `78.9 ms`) dá-se a travessia do Oceano Atlântico por cabo submarino, que é o ponto mais marcante da rota devido ao aumento imediato de cerca de `73 ms` na latência. Depois passa por Madrid e entra na rede académica europeia GÉANT em Lisboa.
  3. **Portugal e UMinho (Saltos 18 a 27):** O tráfego entra na rede nacional FCCN (Lisboa e Porto), passa pela *firewall* da Universidade do Minho (salto 23) e chega finalmente ao servidor `marco.uminho.pt` no salto 27 com um tempo médio total de **`98.0 ms`**.

* **ii. Analisando os tempos de resposta e as perdas de pacotes, diga, justificando, se nessa rota há algum nó com um possível congestionamento de tráfego e/ou problema de outra natureza.**

  **Não existe qualquer congestionamento nem falha de rede.** Os tempos de resposta mantêm-se estáveis ao longo de todo o percurso — a única subida acentuada acontece no salto 11 (`78.9 ms`), o que é perfeitamente normal por causa da longa distância física atravessada no Oceano Atlântico.

  Quanto aos saltos que mostram `100% No reply` (saltos 8, 22, 24, 25 e 26), não representam perdas reais de pacotes, pois os dados continuam a passar e chegam sem erros ao destino final (`0%` de perda no salto 27). Isso acontece apenas porque esses *routers* e *firewalls* (especialmente dentro da rede da UMinho) estão configurados por motivos de segurança para bloquear respostas ICMP para o exterior.

### Questões 3

 **a. Análise da primeira mensagem ICMP e da fragmentação**

Ao localizar a primeira mensagem ICMP capturada no Wireshark (pacote **n.º 1672**, correspondente ao primeiro *Echo (ping) request* enviado da máquina `172.26.156.27` para o servidor `193.136.9.240`), verifica-se que o datagrama IP remontado tem um tamanho total de **6129 bytes** (resultante dos $6100 + 21 = 6121$ bytes de dados do *ping* somados aos 8 bytes do cabeçalho ICMP, mais os 20 bytes do cabeçalho IPv4, totalizando $6121 + 8 + 20 = 6149$ bytes de camada de rede, sendo o último fragmento de 243 bytes).

* **i) Porque é que houve necessidade de fragmentar o pacote inicial?**
  Porque o tamanho total do datagrama IP gerado pelo comando `ping` ultrapassa largamente o **MTU (*Maximum Transmission Unit*)** da rede física subjacente (tipicamente **1500 bytes** nas redes Ethernet). Como a camada de ligação de dados não consegue transmitir numa única trama um pacote maior do que o seu MTU, o protocolo IPv4 teve de dividir o datagrama original em vários fragmentos menores para que pudessem circular na rede.

* **ii) Em que equipamento da rede ocorreu essa fragmentação?**
  A fragmentação ocorreu logo **no próprio equipamento de origem** (o computador que executou o comando `ping`, com o endereço IP `172.26.156.27`). Como a captura do Wireshark foi realizada diretamente na interface de rede da máquina emissora e os pacotes já saem divididos em fragmentos antes mesmo de chegarem ao primeiro *router* (*default gateway*), confirma-se que foi a pilha protocolar do próprio *host* de origem a fragmentar o datagrama.

**b. Análise do primeiro fragmento do datagrama IP (pacote #1668)**

*(Nota: Anexar a captura de ecrã referente ao pacote #1668.)*

* **i) Que informação no cabeçalho indica que o datagrama foi fragmentado?**
  A presença da *flag* **MF (*More Fragments*)** ativa a `1` (`Flags: 0x1, More fragments`), o que indica ao recetor que este pacote faz parte de uma sequência fragmentada e que existem mais fragmentos a seguir a este.

* **ii) Que informação no cabeçalho IP indica que se trata do primeiro fragmento?**
  O campo **Fragment Offset** com o valor **`0`** (`Fragment Offset: 0`). Como o deslocamento (*offset*) mede a posição dos dados deste fragmento relativamente ao início do datagrama original, o valor zero confirma que transporta os primeiros bytes da mensagem e que é, portanto, o primeiro fragmento.

* **iii) Qual é o tamanho deste fragmento?**
  Ao nível da camada de rede (IPv4), o fragmento tem **1500 bytes** de tamanho total (`Total Length: 1500`), compostos por **20 bytes** de cabeçalho IPv4 (`Header Length: 20 bytes`) e **1480 bytes** de dados (*payload*). Ao nível da camada física/ligação (trama Ethernet capturada), ocupa **1514 bytes** no total (somando os 14 bytes do cabeçalho Ethernet II).

---

**c. Análise do segundo fragmento do datagrama IP original (pacote #1669)**

*(Nota: Anexar a captura de ecrã referente ao pacote #1669.)*

* **Que informação do cabeçalho IP indica que não se trata do primeiro fragmento?**
  O campo **Fragment Offset** apresenta um valor diferente de zero — concretamente **`1480`** (`Fragment Offset: 1480`). Este valor indica que os dados transportados neste pacote começam exatamente após os primeiros 1480 bytes de dados enviados no primeiro fragmento.

* **Há mais fragmentos? O que nos permite afirmar isso?**
  **Sim, existem mais fragmentos.** Podemos afirmá-lo porque a *flag* **MF (*More Fragments*)** continua ativa a `1` (`Flags: 0x1, More fragments`), sinalizando que este ainda não é o último bloco do datagrama original e que o equipamento de destino deve continuar à espera de fragmentos subsequentes.

---

**d. Indique os campos que mudam no cabeçalho IP entre os diferentes fragmentos, e explique a forma como essa informação permite reconstruir o datagrama original.**

Ao comparar os cabeçalhos IPv4 dos vários fragmentos pertencentes ao mesmo datagrama (`Identification: 0x75e8`), verifica-se que alteram apenas **quatro campos**:

1. **Fragment Offset:** Muda sequencialmente (`0` no 1.º fragmento, `1480` no 2.º, `2960` no 3.º, `4440` no 4.º e `5920` no 5.º e último fragmento).
2. **Flags (*More Fragments* - MF):** Mantém-se a `1` (`0x1`) em todos os fragmentos intermédios e passa para `0` (`0x0`) apenas no último fragmento (`#1672`).
3. **Total Length:** É de `1500` bytes nos primeiros quatro fragmentos e muda para `229` bytes no último fragmento (que transporta apenas os dados restantes).
4. **Header Checksum:** É recalculado em cada fragmento (`0xcb8a`, `0xcad1`, ..., `0xed9d`) porque os campos acima sofrem alterações.

**Como esta informação permite reconstruir o datagrama original:**
* **Agrupamento:** O equipamento de destino utiliza primeiro os campos constantes (**Identification**, **Source Address**, **Destination Address** e **Protocol**) para saber que todos estes fragmentos pertencem exatamente ao mesmo datagrama original.
* **Ordenação dos dados:** Com base no valor do **Fragment Offset**, o destino sabe a posição exata (em bytes) onde cada bloco de dados deve ser encaixado na memória, garantindo a ordem correta mesmo que os fragmentos cheguem fora de sequência pela rede.
* **Deteção do fim da mensagem:** Quando recebe o fragmento que tem a *flag* **MF a `0`** e soma o respetivo **Fragment Offset** ao tamanho dos seus dados (`Total Length - 20`), o destino conhece o tamanho total exato do datagrama e confirma que já recebeu todos os pedaços para remontar o pacote completo.

---

**e. Como se deteta o último fragmento correspondente ao datagrama original? Estabeleça um filtro no Wireshark que permita listar o último fragmento do primeiro datagrama IP segmentado.**

**Como se deteta o último fragmento:**
O último fragmento de um datagrama IP segmentado é identificado pela combinação de duas condições no cabeçalho IPv4:
1. A *flag* **MF (*More Fragments*)** encontra-se a **`0`** (desativada), indicando que já não existem mais fragmentos a seguir.
2. O campo **Fragment Offset** apresenta um valor **maior que `0`** (o que o distingue de um pacote normal que nunca chegou a ser fragmentado, o qual também tem `MF = 0`, mas tem `Fragment Offset = 0`).

**Filtro no Wireshark para listar o último fragmento do primeiro datagrama:**
Para isolar especificamente o último fragmento do primeiro datagrama enviado (`Identification: 0x75e8`), aplica-se a seguinte expressão na barra de *display filter*:

`ip.id == 0x75e8 && ip.flags.mf == 0 && ip.frag_offset > 0`

*(Nota: Caso se pretenda listar os últimos fragmentos de todos os datagramas segmentados na captura, basta remover a condição do identificador e usar apenas `ip.flags.mf == 0 && ip.frag_offset > 0`.)*

---

**f. Identifique o equipamento onde o datagrama IP original é reconstruído a partir dos fragmentos. A reconstrução poderia ter ocorrido noutro equipamento diferente do identificado? Porquê?**

**Equipamento onde ocorre a reconstrução:**
O datagrama IP original é reconstruído exclusivamente no **equipamento de destino final** — neste caso, no servidor `marco.uminho.pt` (com o endereço IP `193.136.9.240`), para os pedidos (*Echo request*), e no computador de origem (`172.26.156.27`), para as respetivas respostas (*Echo reply*).

**A reconstrução poderia ter ocorrido noutro equipamento diferente? Porquê?**
**Não, não poderia ter ocorrido em nenhum equipamento intermédio (como *routers* ou *switches*).** Na arquitetura da Internet (protocolo IPv4), os *routers* ao longo do percurso apenas encaminham cada fragmento de forma independente, com base no seu cabeçalho IP, sem os reter nem remontar. Isto acontece por três razões principais:
1. **Independência de rotas:** Os fragmentos de um mesmo datagrama podem seguir caminhos diferentes pela rede até ao destino, pelo que um *router* intermédio pode nem sequer receber todos os fragmentos.
2. **Desempenho e memória:** Exigir que os *routers* armazenem fragmentos em *buffer* e aguardem pela chegada de todos para os remontar consumiria demasiada memória e processamento, introduzindo atrasos elevados no encaminhamento do tráfego.
3. **Possibilidade de nova fragmentação:** Se um fragmento atravessar posteriormente uma ligação com um MTU ainda mais pequeno, pode voltar a ser subdividido sem necessidade de ter sido remontado antes.

---

**g. Por que razão apenas o primeiro fragmento de cada pacote é identificado como sendo um pacote ICMP?**

Quando um datagrama IP é fragmentado, o cabeçalho de nível superior — neste caso, o **cabeçalho ICMP** (8 bytes, que contém o tipo de mensagem *Echo Request/Reply*, o código, o *checksum*, o identificador e o número de sequência) — **não é duplicado** em todos os fragmentos. 

Esse cabeçalho encontra-se encapsulado **apenas no início dos dados do primeiro fragmento** (`Fragment Offset: 0`). Os restantes fragmentos transportam exclusivamente a continuação dos dados (*payload* da mensagem *ping*) precedidos apenas por um novo cabeçalho IPv4.

Assim, ao inspecionar cada fragmento individualmente na rede:
* O **primeiro fragmento** contém logo a seguir ao cabeçalho IPv4 os 8 bytes do cabeçalho ICMP, permitindo aos analisadores de protocolos (como o Wireshark, quando a remontagem de IPv4 está desativada) identificá-lo e descodificá-lo como um pacote **ICMP**.
* Os **fragmentos seguintes** (`Fragment Offset > 0`), apesar de manterem o campo `Protocol: ICMP (1)` no cabeçalho IPv4, transportam apenas bytes de dados brutos sem qualquer cabeçalho ICMP no início, sendo por isso apresentados simplesmente como fragmentos **IPv4** (*Fragmented IP protocol*).

---

**h. Determine o valor máximo de SIZE sem que ocorra fragmentação do pacote? Justifique o valor obtido, relacionando-o com o MTU (*Maximum Transmission Unit*) da rede.**

Executando o comando `ping -M do -s SIZE marco.uminho.pt` no terminal, verifica-se que o valor máximo de `SIZE` que permite obter resposta sem ocorrer fragmentação é **`1472` bytes**. Se tentarmos enviar um pacote com `SIZE = 1473`, o sistema operativo rejeita o envio com a mensagem de erro `ping: local error: message too long, mtu=1500`.

**Justificação e relação com o MTU da rede:**
O **MTU (*Maximum Transmission Unit*)** da rede Ethernet utilizada é de **1500 bytes**, o que representa o tamanho máximo total (em bytes) que um datagrama IPv4 pode ter para ser encapsulado e transmitido numa única trama de camada de ligação sem ser dividido.

Como o datagrama IPv4 tem de transportar os cabeçalhos protocolares juntamente com os dados do utilizador (`SIZE`), temos de descontar o espaço ocupado por esses cabeçalhos ao MTU total:
* **Cabeçalho IPv4:** 20 bytes (sem opções adicionais)
* **Cabeçalho ICMP:** 8 bytes
* **Overhead total dos cabeçalhos:** $20 + 8 = 28\text{ bytes}$

Subtraindo esses 28 bytes ao MTU da rede, obtemos o limite máximo para o campo de dados do pacote ICMP (`SIZE`):

$$\text{SIZE}_{\text{máx}} = \text{MTU} - (\text{Cabeçalho IPv4} + \text{Cabeçalho ICMP}) = 1500 - (20 + 8) = \mathbf{1472\text{ bytes}}$$

Assim, com `SIZE = 1472`, o datagrama IPv4 fica exatamente com $1472 + 8 + 20 = 1500\text{ bytes}$, coincidindo com o MTU máximo da rede e evitando a fragmentação.

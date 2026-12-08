# Casos de teste: App Música nas Escolas (versão Flutter)

Mesmos casos da versão Kotlin (fase 4 do planejamento), refeitos no app Flutter: casos positivos, negativos e de borda de F1 a F9, plano de teste de responsividade e registro de defeitos.

Como ler a tabela:
- **Tipo**: P = positivo (o caminho normal funciona), N = negativo (o app recusa o que é errado), B = borda (situação rara ou no limite).
- **Verificado em**:
  - **Teste** indica o teste automático em `test/` (arquivo e nome do teste).
  - **Emulador** indica teste manual feito no emulador, em 08/12/2026, salvo outra data indicada.

Dados usados: o cenário fictício de `lib/dados/dados_exemplo.dart`, com a coordenadora Helena Prado, 8 acadêmicos, 5 escolas, 10 turmas, cerca de 25 alunos por turma e 49 instrumentos. A aula de hoje começa pendente.

Testes automáticos: `flutter test`. São **37 testes, todos passando** (em 08/12/2026).

---

## F1. Seleção de perfil

| ID | Tipo | Como testar | Resultado esperado | Verificado em |
|---|---|---|---|---|
| CT-F1-01 | P | Tocar em "Entrar como Coordenador" | Abre o Painel, com as abas Painel, Cadastros e Relatório | Emulador; Teste `telas_test` "coordenador entra no painel e abre o relatório" |
| CT-F1-02 | P | Tocar em "Entrar como Acadêmico" e escolher um nome | Abre o Início, com as abas Início, Agenda e Turmas e só as aulas desse acadêmico | Emulador; Teste `telas_test` "acadêmico escolhe o nome e vê as aulas de hoje" |
| CT-F1-03 | B | Desativar um acadêmico em Cadastros e abrir a lista "Quem é você?" | O acadêmico desativado não aparece na lista, mas continua cadastrado | Emulador; Teste `cadastros_test` "acadêmico valida e-mail e período, e desativar não apaga" |
| CT-F1-04 | P | Tocar no botão de sair, no topo | Volta para a seleção de perfil | Emulador |

## F2. Início (aulas de hoje)

| ID | Tipo | Como testar | Resultado esperado | Verificado em |
|---|---|---|---|---|
| CT-F2-01 | P | Entrar como Ana Beatriz numa terça-feira | Mostra a aula de Musicalização das 08:00, com o status "Pendente" e o botão "Fazer chamada" | Emulador |
| CT-F2-02 | P | Acadêmico com duas aulas no mesmo dia | As aulas aparecem em ordem de horário | Teste `agenda_test` "aulas do dia ordenadas por horário" |
| CT-F2-03 | B | Entrar num dia em que o acadêmico não tem aula | Mostra "Nenhuma aula hoje" | Emulador (Bruno Lima, terça); Teste `agenda_test` "dia sem turma fica vazio" |
| CT-F2-04 | P | Salvar a aula de hoje e voltar ao Início | O cartão passa de "Pendente" para "Realizada" | Emulador, inclusive girando o celular com a aula aberta (defeito D-07) |

## F3. Agenda semanal

| ID | Tipo | Como testar | Resultado esperado | Verificado em |
|---|---|---|---|---|
| CT-F3-01 | P | Abrir a aba Agenda | As aulas da semana aparecem agrupadas por dia, só as turmas do acadêmico | Emulador; Teste `agenda_test` "semana agrupa por dia só com as turmas do acadêmico" |
| CT-F3-02 | P | Olhar uma aula de um dia que já passou | Mostra o status registrado (Realizada ou Não realizada) | Emulador; Teste `agenda_test` "aula passada vem com o registro" |

## F4. Chamada

| ID | Tipo | Como testar | Resultado esperado | Verificado em |
|---|---|---|---|---|
| CT-F4-01 | P | Abrir "Fazer chamada", desmarcar 2 alunos, preencher o conteúdo e salvar | O contador mostra "24 de 26 presentes"; o app salva 26 presenças, das quais 2 são faltas | Emulador; Teste `aula_test` "salva chamada com todos presentes menos os desmarcados" |
| CT-F4-02 | N | Abrir a aula de uma data futura (RN3) | Na agenda, a aula futura não tem botão para abrir. Se aberta, mostra "Esta aula ainda não aconteceu..." e não deixa salvar, nem para o coordenador | Emulador (agenda do Bruno); Teste `aula_test` "RN3: não deixa fazer chamada de data futura" |
| CT-F4-03 | N | Acadêmico abre a aula de uma turma que não é dele (RN2) | Mostra "Esta turma não é sua. Você pode ver, mas não editar." e desliga os campos | Teste `aula_test` "RN2: acadêmico não edita turma de outro" (pelas telas o acadêmico não chega a turmas de outro) |
| CT-F4-04 | B | Fazer a chamada de uma turma sem alunos | Aparece o aviso de turma sem alunos. "Realizada" não salva; "Não realizada" com motivo salva | Emulador; Teste `aula_test` "turma sem alunos só salva como não realizada" |
| CT-F4-05 | B | Desmarcar alunos e girar o celular antes de salvar | As marcações e o texto digitado continuam | Emulador |
| CT-F4-06 | B | Desativar um aluno e abrir uma chamada nova e uma antiga | O aluno não aparece na chamada nova e continua na chamada antiga (RN8) | Emulador; Teste `cadastros_test` "aluno desativado sai da chamada mas não é apagado" |
| CT-F4-07 | B | Cadastrar um aluno novo na turma e abrir a chamada | O aluno aparece em ordem alfabética, e não no fim da lista (defeito D-01) | Emulador; Teste `aula_test` "chamada em ordem alfabética mesmo com aluno cadastrado depois" |

## F5. Diário de aula

| ID | Tipo | Como testar | Resultado esperado | Verificado em |
|---|---|---|---|---|
| CT-F5-01 | N | Marcar "Realizada" e salvar sem preencher "O que foi trabalhado" (RN4) | O app rola a tela até o campo, mostra "Conte o que foi trabalhado na aula" embaixo dele e abre o teclado. A aula não é salva | Emulador (defeito D-06); Teste `aula_test` "RN4: realizada exige conteúdo" |
| CT-F5-02 | N | Marcar "Não realizada" e salvar sem motivo | Mostra "Informe o motivo" no campo e abre o teclado | Emulador; Teste `aula_test` "não realizada exige motivo e fica sem chamada" |
| CT-F5-03 | P | Marcar "Não realizada", escrever o motivo e salvar | Salva sem chamada, e a aula aparece como "Não realizada" | Emulador; Teste `aula_test` "não realizada exige motivo e fica sem chamada" |
| CT-F5-04 | B | Acadêmico abre uma aula registrada há mais de 7 dias (RN5) | Mostra "Passaram mais de 7 dias desta aula. Só o coordenador pode editar." e não tem Salvar; para o coordenador, a aula continua editável | Emulador (lado do acadêmico); Teste `aula_test` "RN5: acadêmico edita até 7 dias depois, depois só o coordenador" |
| CT-F5-05 | P | Editar uma aula já salva e salvar de novo | Substitui a chamada anterior, sem duplicar presenças | Emulador (24 → 23 de 26); Teste `dados_test` "salvar aula nova e editar substitui as presenças" |

## F6. Histórico da turma

| ID | Tipo | Como testar | Resultado esperado | Verificado em |
|---|---|---|---|---|
| CT-F6-01 | P | Abrir a aba Turmas | Mostra só as turmas do acadêmico, na ordem dos dias da semana | Emulador; Teste `historico_test` "turmas só do acadêmico, na ordem da semana" |
| CT-F6-02 | P | Tocar numa turma | Lista as aulas da mais recente para a mais antiga, com conteúdo, observações e a presença (ex.: "23 de 28 presentes") | Emulador; Teste `historico_test` "histórico da mais recente para a mais antiga, com presença" |
| CT-F6-03 | P | Tocar numa aula do histórico | Abre a tela Aula com as mesmas regras de edição (RN5) | Emulador |

## F7. Cadastros (somente coordenador)

| ID | Tipo | Como testar | Resultado esperado | Verificado em |
|---|---|---|---|---|
| CT-F7-01 | N | Entrar como acadêmico e procurar os cadastros (RN7) | As abas do acadêmico não têm Cadastros, e não há caminho para essas telas | Emulador; Teste `telas_test` "acadêmico escolhe o nome e vê as aulas de hoje" |
| CT-F7-02 | N | Salvar uma escola sem nome ou sem rede | Mostra "Campo obrigatório" ou "Escolha uma opção" no campo | Emulador (defeito D-08); Teste `cadastros_test` "escola exige nome e rede" |
| CT-F7-03 | N | Salvar um acadêmico com o e-mail "iris@" ou com período 11 | Mostra "E-mail inválido" ou "Informe um período de 1 a 10" | Emulador; Teste `cadastros_test` "acadêmico valida e-mail e período, e desativar não apaga" |
| CT-F7-04 | N | Salvar uma turma vazia, ou com o fim antes do início | Mostra "Escolha uma opção" ou "O fim precisa ser depois do início" | Emulador; Teste `cadastros_test` "turma valida horário e editar não duplica" |
| CT-F7-05 | P | Editar uma turma e salvar | Altera a turma existente, sem criar outra | Teste `cadastros_test` "turma valida horário e editar não duplica"; Emulador (edição de escola: continuou "5 ativos de 5") |
| CT-F7-06 | N | Adicionar um aluno com o nome em branco | Mostra "Campo obrigatório" | Emulador; Teste `cadastros_test` "aluno desativado sai da chamada mas não é apagado" |
| CT-F7-07 | B | Desligar "Ativo" numa escola, turma, aluno ou acadêmico (RN8) | O registro some das escolhas, mas continua na lista de cadastro e no histórico | Emulador (aluno e acadêmico); Teste `cadastros_test` (3 testes) |
| CT-F7-08 | B | Escolher a hora no relógio e girar o celular antes de confirmar | O relógio continua aberto e, ao confirmar, a hora vai para o campo | Emulador |
| CT-F7-09 | B | Cadastrar escola, acadêmico e aluno com nomes muito longos (80 a 90 letras) | O nome quebra em várias linhas nas listas, nos cartões, na chamada e no relatório. Só é cortado com "…" no título do topo e no menu suspenso. Nada se sobrepõe, nem no celular pequeno deitado | Emulador (defeito D-10) |

## F8. Relatório (somente coordenador)

| ID | Tipo | Como testar | Resultado esperado | Verificado em |
|---|---|---|---|---|
| CT-F8-01 | P | Abrir o Relatório com o filtro padrão (últimos 30 dias, todas as escolas) | Mostra as aulas realizadas e não realizadas, os alunos atendidos, as horas por acadêmico e a frequência por turma | Emulador |
| CT-F8-02 | P | Filtrar por uma escola | Os totais batem com as aulas daquela escola no período | Teste `relatorio_test` "totais batem com as aulas do período e o filtro de escola" |
| CT-F8-03 | B | Escolher um período sem nenhuma aula | Mostra "Nenhuma aula registrada no período" e a sugestão de trocar o filtro | Emulador (01/11 a 02/11); Teste `relatorio_test` "período sem aulas diz isso no texto" |
| CT-F8-04 | P | Conferir as horas (RN6) | São a soma da duração das aulas realizadas, por exemplo "4h30" | Teste `relatorio_test` "horas formatadas" e "totais batem…" |
| CT-F8-05 | P | Tocar em "Compartilhar resumo" | Abre o menu de compartilhar do Android com o texto do relatório | Emulador (02/12/2026) |
| CT-F8-06 | N | Abrir o calendário do período e tentar escolher uma data futura | As datas futuras ficam apagadas e não respondem ao toque | Emulador |
| CT-F8-07 | B | Mudar o filtro e girar o celular | O período e a escola escolhidos continuam | Emulador (defeito D-07); Teste `telas_test` "girar a tela não recria a aba: o filtro do relatório continua" |

## F9. Instrumentos e Painel (somente coordenador)

| ID | Tipo | Como testar | Resultado esperado | Verificado em |
|---|---|---|---|---|
| CT-F9-01 | N | Salvar um instrumento sem tipo, sem patrimônio ou com um patrimônio repetido | Mostra "Campo obrigatório" ou "Já existe um instrumento com este número" | Emulador; Teste `instrumentos_test` "instrumento valida campos e empréstimo" |
| CT-F9-02 | N | Emprestar um instrumento com saída no futuro, ou com devolução antes da saída | Mostra "A saída não pode ser no futuro" ou "A devolução não pode ser antes da saída" | Emulador (devolução antes da saída); Teste `instrumentos_test` "instrumento valida campos e empréstimo" |
| CT-F9-03 | P | Conferir a falta por turma no Relatório | Falta = alunos ativos menos instrumentos em bom estado e ativos da escola (nunca negativa) | Emulador; Teste `instrumentos_test` "falta por turma conta só os bons e ativos" |
| CT-F9-04 | P | Abrir o Painel | Mostra o resumo da semana, o MNE-049 com Henrique e a devolução atrasada, e os alunos com 3 faltas seguidas | Emulador; Teste `instrumentos_test` (3 testes) |
| CT-F9-05 | P | Tocar nos atrasados, registrar a devolução (Ninguém) e voltar ao Painel | O instrumento sai da lista de atrasados ("Nenhum no momento.") | Emulador |
| CT-F9-06 | P | Abrir Cadastros → Instrumentos | A lista mostra primeiro os atrasados, depois os emprestados e por último os desativados | Emulador; Teste `instrumentos_test` "instrumentos emprestados e atrasados vêm primeiro na lista" |

---

## Casos de borda pedidos no planejamento (fase 4)

| Caso | Onde está |
|---|---|
| Turma sem alunos cadastrados | CT-F4-04 |
| Chamada de uma data futura | CT-F4-02 |
| Acadêmico tentando acessar uma turma que não é dele | CT-F4-03 |
| Aula editada depois de 7 dias | CT-F5-04 |
| Relatório de um período sem nenhuma aula | CT-F8-03 |
| Aluno desativado no meio do semestre | CT-F4-06, CT-F7-07 |
| Nome de aluno ou escola muito longo | CT-F7-09 |
| Girar o celular no meio da chamada | CT-F4-05, CT-F2-04 |

---

## Plano de teste de responsividade

Emulador base: Medium Phone, API 37. Os outros tamanhos foram simulados com `adb shell wm size` e `wm density`, com o app aberto.

| Dispositivo | Tamanho | Como simular | Em pé | Deitado |
|---|---|---|---|---|
| Celular pequeno (5") | 360×640 dp | `wm size 720x1280` e `wm density 320` | Passou | Passou |
| Celular grande (6,7") | 411×914 dp | Medium Phone, sem mudança | Passou | Passou (ver observação 1) |
| Tablet (10") | 800×1280 dp | `wm size 1600x2560` e `wm density 320` | Passou (depois do D-09) | Passou (depois do D-09) |

Telas conferidas em cada tamanho: Perfil, Início, Agenda, Turmas, Histórico, Aula, Painel, Cadastros, as listas e formulários de cadastro e o Relatório. Em todos os tamanhos o log do Flutter não registrou nenhum texto ou elemento cortado ("overflowed").

O que conferir:
- Nada cortado nem sobreposto.
- Botão principal alcançável.
- Áreas de toque com 48 dp ou mais.
- Erro de validação visível.
- Relógio e calendário continuam valendo depois de girar a tela.

Observações:
1. No celular deitado, a Aula fica em duas colunas e o botão Salvar fica no fim da coluna da esquerda. É preciso rolar um pouco para chegar a ele.
2. Com 600 dp ou mais de largura, as abas viram uma barra lateral, as listas ficam em duas colunas, e a Aula e o Relatório viram dois painéis. A chamada usa 2 colunas a partir de 720 dp.

---

## Registro de defeitos

Os defeitos D-01 a D-05 foram encontrados na versão Kotlin. A regra do D-01 (chamada em ordem alfabética) foi trazida para o Flutter e tem teste. D-02 a D-05 eram de telas XML que o Flutter não usa. Abaixo, os defeitos encontrados nos testes do app Flutter, todos corrigidos.

| ID | Onde | Defeito | Correção | Teste que cobre |
|---|---|---|---|---|
| D-06 | Aula (F4, F5), no celular | Ao salvar sem conteúdo ou sem motivo, o erro aparecia embaixo do campo, que fica depois da chamada inteira. Quem tocava em Salvar não via nada | O app dá foco no campo com erro: a tela rola até ele, o teclado abre e sobra margem para a mensagem não ficar atrás do teclado (`lib/telas/aulas.dart`) | CT-F5-01, CT-F5-02 |
| D-07 | Abas (todas) | Girar o celular troca a barra de abas de lugar e recriava a aba. Com a Aula aberta, o Início continuava "Pendente" depois de salvar, e o Relatório perdia o filtro | Cada aba tem uma chave global, que preserva a aba ao girar (`lib/telas/area.dart`) | CT-F2-04, CT-F8-07; `telas_test` "girar a tela não recria a aba…" |
| D-08 | Formulários (F7, F9) | Escolher uma opção num menu com o teclado aberto fazia o teclado voltar, cobrindo o Salvar | O menu tira o foco do campo de texto antes de abrir (`Escolha`, em `lib/telas/comum.dart`) | CT-F7-02 |
| D-09 | Tablet e celular deitado | Nas abas com pouco conteúdo (Início, Turmas, Painel, Cadastros), o conteúdo ficava no meio da altura da tela | A aba ocupa toda a altura ao lado da barra lateral (`lib/telas/area.dart`) | Responsividade; `telas_test` "tablet: o conteúdo da aba começa no topo…" |
| D-10 | Lista de escolas (F7) | Escola sem endereço aparecia como "Municipal · ", com o separador sobrando | O separador só aparece quando há endereço (`lib/telas/cadastros.dart`) | CT-F7-09 |
| D-11 | Chamada de turma sem alunos (F4) | A dica "Todos começam presentes. Desmarque quem faltou." aparecia com 0 alunos | A dica só aparece quando a turma tem alunos (`lib/telas/aulas.dart`) | CT-F4-04 |

## Limitações conhecidas (não são defeitos)

- Os dados ficam só na memória e somem ao fechar o app, como decidido no escopo. Não feche o app durante a apresentação.
- Desativar uma escola ou um acadêmico não passa as turmas dele para outra pessoa. O coordenador edita cada turma.
- Na tela larga, marcar "Não realizada" deixa a coluna da direita vazia, porque não há chamada.
- Com o teclado aberto, o botão Salvar dos formulários fica atrás dele. É o comportamento normal do Android: basta fechar o teclado.
- O campo de nome do aluno põe maiúscula em cada palavra ("Da Silva"). Dá para corrigir digitando.
- No calendário do período, o leitor de tela lê "9 de nov. to 8 de dez." com "to" em inglês. O texto vem do próprio Flutter, não do app; na tela aparece "9 de nov. – 8 de dez.".
- O texto digitado pelo `adb shell input text` passa pelo corretor do teclado do emulador. Isso é do teclado, não do app.

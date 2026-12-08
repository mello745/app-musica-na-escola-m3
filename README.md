# Música nas Escolas

> Agenda, chamada e diário de aula do Música nas Escolas em um só lugar.

App Android para o projeto de extensão **Música nas Escolas**. No projeto, acadêmicos do curso de Música da Univali dão aulas de coral, instrumento e musicalização em escolas públicas de Itajaí.
- O **acadêmico** vê a agenda, faz a chamada e registra a aula pelo celular.
- O **coordenador** cadastra escolas, turmas, alunos e instrumentos, acompanha as aulas e gera o relatório do projeto sem retrabalho.

Trabalho da disciplina de Dispositivos Móveis, Univali. Esta é a versão em **Flutter**. A primeira versão, em Kotlin com telas em XML, e a documentação do projeto (escopo e planejamento) estão em [trabalho-dispositivos-moveis-m3](https://github.com/mello745/trabalho-dispositivos-moveis-m3).

## Equipe

- Gustavo Mello
- Heloisa Born
- Erick Franzman
- Kauan Leal
- Eduardo Fabeni

## Funcionalidades

| | Funcionalidade | Perfil |
|---|---|---|
| F1 | Seleção de perfil (Acadêmico ou Coordenador) | Todos |
| F2 | Início: as aulas de hoje, com status Pendente, Realizada ou Não realizada | Acadêmico |
| F3 | Agenda da semana, agrupada por dia | Acadêmico |
| F4 | Chamada: todos começam presentes, e o acadêmico desmarca quem faltou | Acadêmico |
| F5 | Diário: o que foi trabalhado e observações, ou "Não realizada" com o motivo | Acadêmico |
| F6 | Histórico da turma, da aula mais recente para a mais antiga | Acadêmico |
| F7 | Cadastros de escolas, turmas e alunos, e acadêmicos | Coordenador |
| F8 | Relatório por período e escola: aulas, alunos atendidos, horas por acadêmico e frequência. Pode ser compartilhado como texto | Coordenador |
| F9 | Instrumentos: acervo, empréstimos, devoluções atrasadas e falta de instrumentos por turma | Coordenador |
| — | Painel: resumo da semana, devoluções atrasadas e alunos com 3 faltas seguidas | Coordenador |

**Principais regras de negócio:**
- A chamada só pode ser feita no dia da aula ou depois (RN3).
- Uma aula realizada exige o conteúdo (RN4).
- O acadêmico edita a aula até 7 dias depois; após esse prazo, só o coordenador edita (RN5).
- As horas do acadêmico são a soma da duração das aulas realizadas (RN6).
- Nada é apagado, os cadastros são desativados (RN8).

O app é responsivo. Com 600 dp ou mais de largura (celular deitado ou tablet), as abas vão para uma barra lateral, as listas ficam em duas colunas e as telas de Aula e Relatório ficam em dois painéis.

## Como rodar

Requisitos: Flutter 3.50 ou mais novo (Dart 3.14) e Android Studio com o plugin Flutter.

1. Clone o repositório numa pasta **sem acento** e **fora do OneDrive**, por exemplo `D:\Dev\Projetos`.
   - O Android Gradle Plugin (AGP) recusa caminhos com acento no Windows.
   - A sincronização do OneDrive trava a pasta `build/`.
2. No Android Studio, abra a pasta com **File → Open**. Se ele pedir, aponte o Flutter SDK (Settings → Languages & Frameworks → Flutter).
3. Escolha um emulador ou celular com Android 7.0 ou mais novo e clique em **Run**.

Pelo terminal:

```
flutter pub get
flutter run
```

### Para testar ou apresentar
- Para ver uma aula pendente hoje, entre como **Acadêmico**. Escolha **Ana Beatriz Souza** numa terça-feira ou **Eduarda Costa** numa segunda-feira. A tabela de turmas fica em `lib/dados/dados_exemplo.dart`.
- Para ver o Painel com um instrumento atrasado e o Relatório, entre como **Coordenador**.
- Os dados ficam **só na memória**. Ao fechar o app, tudo volta ao cenário de exemplo, por isso não feche o app durante a apresentação.

## Tecnologias

- Flutter e Dart, com Material 3 (pacote `material_ui`) e textos do sistema em português.
- Navegação com `Navigator` e uma área de abas por perfil.
- Lógica separada das telas: cada tela tem uma classe de lógica em `lib/logica` (o papel do ViewModel na versão Kotlin).
- Dados em memória, com um cenário fictício: 8 acadêmicos, 5 escolas, 10 turmas, cerca de 25 alunos por turma e 49 instrumentos.
- Compartilhar o relatório usa o menu de compartilhar do próprio Android, por um canal em `android/app/src/main/kotlin/.../MainActivity.kt`, sem pacotes externos.
- `flutter_test`, nos testes das regras de negócio, dos cálculos do relatório e das telas.

## Estrutura

```
lib/
├── dados/        modelos, datas, dados de exemplo e o Repositorio (consultas e salvamento)
├── logica/       regras de cada tela: agenda, aula, turmas, cadastros, relatório, painel
├── telas/        perfil, abas, aulas, turmas, cadastros, formulários, relatório, painel
├── textos.dart   mensagens de erro e de bloqueio
└── main.dart
test/             testes de regras, dados, relatório e telas
android/          projeto Android gerado pelo Flutter (MainActivity com o canal de compartilhar)
```

## Testes

```
flutter test
```

São 37 testes: as regras RN2 a RN8, os cadastros, o relatório, os instrumentos, o painel, os dados de exemplo e as telas (entrada do acadêmico e do coordenador, girar a tela e o layout de tablet).

Os casos de teste (positivos, negativos e de borda), o teste de responsividade e o registro de defeitos desta versão estão em [docs/03-casos-de-teste.md](docs/03-casos-de-teste.md).

## Limitações conhecidas

- Não há banco de dados. Os dados somem ao fechar o app, como decidido no escopo.
- Desativar uma escola ou um acadêmico não passa as turmas dele para outra pessoa. O coordenador precisa editar cada turma.
- Os dados de exemplo são fictícios. Os alunos têm só nome e turma, sem CPF, endereço ou foto.

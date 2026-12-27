<p align="center">
  <img src="docs/banner.png" alt="Serene Habit Tracker" width="420" />
</p>

# Serene Habit Tracker

Aplicativo Android, feito em Flutter, para acompanhamento de hábitos diários com um visual calmo e minimalista.

## Funcionalidades

- Login e logout com Google (Firebase Authentication)
- Redirecionamento conforme o estado de autenticação
- Navegação por quatro abas: Hoje, Hábitos, Progresso e Perfil
- Persistência de hábitos no Cloud Firestore (`users/{userId}/habits/{habitId}`)
- Tela **Hoje** com resumo diário, barra de progresso, seletor semanal (`SEG`–`DOM`), constância e checklist em tempo real
- Tela **Hábitos** com estado vazio, listagem em tempo real, sequência de dias seguidos (*streak*), edição, arquivamento e exclusão permanente
- Tela **Hábitos Arquivados** com estado vazio, data de arquivamento, restauração e exclusão permanente
- Tela **Novo Hábito / Editar Hábito** (`/habits/new` e `/habits/edit`) com seleção de dias da semana, horário de lembrete opcional e fluxo de permissão de notificações (com atalho para as configurações do aparelho)
- Agendamento local recorrente de lembretes por dia da semana (`flutter_local_notifications`), sincronizado automaticamente ao criar, editar, arquivar, restaurar ou excluir hábitos
- Tela **Progresso** com estado vazio, ritmo das últimas 2 semanas, destaques objetivos e histórico recente (incluindo hábitos arquivados)
- Tela **Perfil** com dados da conta, logout e exclusão de conta (com confirmação irreversível e remoção dos hábitos no Firestore)
- Testes unitários de domínio, formatadores, utilitários de data e estatísticas de progresso

## Tecnologias

- Flutter e Dart
- Riverpod (estado e injeção de dependências)
- go_router (navegação)
- Firebase Authentication e Google Sign-In
- Cloud Firestore
- `flutter_local_notifications` e `timezone` (lembretes locais)
- `permission_handler` (permissões de notificação)
- `material_ui`

## Arquitetura

Clean Architecture organizada por funcionalidade (*feature-first*), com *Repository pattern*.

```text
lib/
├── app/          roteamento e tema
├── shared/       widgets reutilizáveis
└── features/     cada funcionalidade (domain, data, presentation)
    ├── auth/
    ├── habits/
    ├── profile/
    ├── progress/
    └── today/
```

As camadas são criadas apenas quando há conteúdo para elas.

## Como executar

Pré-requisitos: Flutter, Android SDK (API 37+), Firebase CLI e FlutterFire CLI.

1. Clone o repositório e instale as dependências:
   ```bash
   git clone https://github.com/Lucasscheere/serene_habit_tracker.git
   cd serene_habit_tracker
   flutter pub get
   ```
2. Crie um projeto no Firebase, ative o login com Google e crie o banco **Cloud Firestore**.
3. Publique as regras de segurança do Firestore para isolar os hábitos por usuário:
   ```text
   rules_version = '2';
   service cloud.firestore {
     match /databases/{database}/documents {
       match /users/{userId}/habits/{habitId} {
         allow read, write: if request.auth != null && request.auth.uid == userId;
       }
     }
   }
   ```
4. Gere a configuração do seu projeto:
   ```bash
   flutterfire configure
   ```
5. Registre no Firebase o SHA-1 da sua chave de depuração.
6. Execute:
   ```bash
   flutter run
   ```

# Serene Habit Tracker

Aplicativo Android, feito em Flutter, para acompanhamento de hábitos diários com um visual calmo e minimalista.

> Projeto em desenvolvimento.

## Funcionalidades

**Prontas**
- Login e logout com Google (Firebase Authentication)
- Redirecionamento conforme o estado de autenticação
- Navegação por quatro abas: Hoje, Hábitos, Progresso e Perfil
- Tela de Perfil com dados da conta e logout
- Persistência de hábitos no Cloud Firestore (`users/{userId}/habits/{habitId}`)
- Tela de Hábitos com estado vazio, listagem em tempo real, sequência de dias seguidos (*streak*), arquivamento e exclusão permanente
- Tela de criação de novo hábito com seleção de dias da semana, horário de lembrete opcional e verificação/atalho para permissão de notificações
- Testes unitários do domínio de hábitos (`habit_test.dart`)

**Pendentes / Próximos passos**
- Tela **Hoje** com checklist diário de hábitos
- Tela **Progresso** com histórico e estatísticas (incluindo hábitos arquivados)
- Edição de hábitos existentes
- Visualização de hábitos arquivados
- Agendamento real de notificações locais (`flutter_local_notifications`)
- Exclusão de conta
- Mais testes automatizados (repositório, providers e widgets)

## Tecnologias

- Flutter e Dart
- Riverpod (estado e injeção de dependências)
- go_router (navegação)
- Firebase Authentication e Google Sign-In
- Cloud Firestore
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

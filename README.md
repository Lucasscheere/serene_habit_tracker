# Serene Habit Tracker

Aplicativo Android, feito em Flutter, para acompanhamento de hábitos diários com um visual calmo e minimalista.

> Projeto em desenvolvimento.

## Funcionalidades

**Prontas**
- Login e logout com Google (Firebase Authentication)
- Redirecionamento conforme o estado de autenticação
- Navegação por quatro abas: Hoje, Hábitos, Progresso e Perfil

**Em andamento**
- Tela de Perfil

**Planejadas**
- Criar, editar e arquivar hábitos
- Checklist diário e constância (dias seguidos sem falta)
- Persistência no Cloud Firestore
- Lembretes
- Exclusão de conta

## Tecnologias

- Flutter e Dart
- Riverpod (estado e injeção de dependências)
- go_router (navegação)
- Firebase Authentication e Google Sign-In
- material_ui

## Arquitetura

Clean Architecture organizada por funcionalidade (*feature-first*), com *Repository pattern*.

```
lib/
├── app/          roteamento e theme
├── shared/       widgets reutilizáveis
└── features/     cada funcionalidade (domain, data, presentation)
```

As camadas são criadas apenas quando há conteúdo para elas.

## Como executar

Pré-requisitos: Flutter, Android SDK, Firebase CLI e FlutterFire CLI.

1. Clone o repositório e instale as dependências:
   ```bash
   git clone https://github.com/Lucasscheere/serene_habit_tracker.git
   cd serene_habit_tracker
   flutter pub get
   ```
2. Crie um projeto no Firebase e ative o login com Google.
3. Gere a configuração do seu projeto:
   ```bash
   flutterfire configure
   ```
4. Registre no Firebase o SHA-1 da sua chave de depuração.
5. Execute:
   ```bash
   flutter run
   ```
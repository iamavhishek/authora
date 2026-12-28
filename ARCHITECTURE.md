# Flutter App Architecture

## Overview

This app follows a strict **3-layer architecture**:

```
Repository  --->  Bloc  --->  UI
```

- **UI never talks to Repository directly.**
- **Repository never talks to Bloc's state/event classes.** It only returns plain data (models) or throws errors.
- **Bloc is the only layer allowed to depend on both Repository and UI-facing State/Event.**

Additionally, every feature that reads data and writes data gets **two separate Blocs**:

- `XxxQueryBloc` — handles fetching/reading (GET-like operations)
- `XxxMutationBloc` — handles creating/updating/deleting (POST/PUT/DELETE-like operations)

They never share a Bloc class. They may share a Repository.

---

## Why separate Query and Mutation Blocs

| Concern | Query Bloc | Mutation Bloc |
|---|---|---|
| Purpose | Read data | Change data |
| Typical states | `Loading`, `Loaded(data)`, `Error` | `Idle`, `Submitting`, `Success`, `Failure` |
| Triggers | Page load, pull-to-refresh, pagination | Button tap, form submit |
| Side effects on success | Usually none | Often triggers a Query refetch |
| Lifecycle | Often long-lived, cached | Usually short-lived, one-shot per action |

Keeping them separate avoids bloated Blocs with mixed "loading list" + "submitting form" states, and keeps state machines simple and predictable.

---

## Auth & Security Ownership

The auth boundary is split deliberately. Do not merge these responsibilities:

| Concern | Owner |
|---|---|
| Auth page selection (splash/lock/onboarding/app), lock/unlock, vault key lifecycle, background grace window, native suspension, orphaned vault, reading `onboardingComplete` for page selection | `AuthBloc` |
| Read model for persisted security settings and app preferences | `SecurityQueryBloc` |
| Every persisted security write: vault password provisioning, marking onboarding security complete, app lock, PIN, biometrics, privacy toggles, theme, locale, sort, layout | `SecurityMutationBloc` |
| Onboarding wizard presentation only (page, busy, error) | `OnboardingBloc` |

Rules:

- **One writer.** UI never calls a settings write on `SecurityRepository`; it dispatches a `SecurityMutationEvent`. Ephemeral commands with no persisted state (clipboard copy) are the only exception. Vault password provisioning and the `onboardingComplete` write follow the same rule.
- **One sync point.** Cross-Bloc coordination lives only in `lib/app.dart`. A successful mutation refreshes `SecurityQueryBloc`, and a successful vault setup also tells `AuthBloc` to re-read the persisted flags; lock-critical changes on `SecurityQueryBloc` refresh `AuthBloc`; `AuthBloc` lock changes reload or clear the account query Blocs. Screens must not trigger refreshes themselves.
- **Fail closed.** `AuthBloc` keeps its own snapshot of lock-critical flags. The security gate must render correctly even when the settings read model failed to load, so this duplication is intentional and one-way: settings flow into the auth snapshot, never the reverse.
- **Onboarding.** `OnboardingBloc` owns wizard presentation only; it never calls security operations directly. The screen dispatches security mutations, and the root listener refreshes `AuthBloc` once vault provisioning succeeds.

---

## Folder Structure

```
lib/
 ├── core/
 │    ├── network/
 │    ├── errors/
 │    ├── router/
 │    │    ├── app_router.dart
 │    │    ├── route_names.dart
 │    │    └── route_paths.dart
 │    └── di/                     # dependency injection — see "Dependency Injection" section (check codebase before adding get_it)
 │
 ├── data/
 │    └── <feature>/
 │         ├── models/
 │         ├── datasources/       # remote_data_source.dart, local_data_source.dart
 │         └── repositories/
 │              └── <feature>_repository.dart
 │
 ├── domain/                       # (optional if using clean architecture)
 │    └── <feature>/
 │         ├── entities/
 │         └── repository_interface.dart
 │
 ├── presentation/
 │    ├── shared/
 │    │    └── widgets/
 │    │         ├── buttons/
 │    │         │    ├── app_button.dart
 │    │         │    └── app_icon_button.dart
 │    │         ├── form_fields/
 │    │         │    ├── app_text_form_field.dart
 │    │         │    ├── app_dropdown_form_field.dart
 │    │         │    └── app_checkbox_form_field.dart
 │    │         └── feedback/
 │    │              ├── app_loading_indicator.dart
 │    │              └── app_error_view.dart
 │    │
 │    └── <feature>/
 │         ├── bloc/
 │         │    ├── query/
 │         │    │    ├── <feature>_query_bloc.dart
 │         │    │    ├── <feature>_query_event.dart
 │         │    │    └── <feature>_query_state.dart
 │         │    └── mutation/
 │         │         ├── <feature>_mutation_bloc.dart
 │         │         ├── <feature>_mutation_event.dart
 │         │         └── <feature>_mutation_state.dart
 │         ├── pages/
 │         │    └── <feature>_page.dart
 │         └── widgets/            # feature-specific widgets only
 │
 └── main.dart
```

---

## Layer Responsibilities

### 1. Repository Layer

- Talks to data sources (REST API, local DB, cache).
- Returns plain Dart models or domain entities — **never** Bloc states/events.
- Throws typed exceptions (e.g. `ServerException`, `CacheException`) — never Bloc-aware objects.
- Has **no knowledge** that Bloc or UI exist.

```dart
abstract class UserRepository {
  Future<List<User>> fetchUsers();          // used by Query Bloc
  Future<User> createUser(UserInput input); // used by Mutation Bloc
  Future<void> deleteUser(String id);       // used by Mutation Bloc
}

class UserRepositoryImpl implements UserRepository {
  final UserRemoteDataSource remote;
  UserRepositoryImpl(this.remote);

  @override
  Future<List<User>> fetchUsers() => remote.getUsers();

  @override
  Future<User> createUser(UserInput input) => remote.postUser(input);

  @override
  Future<void> deleteUser(String id) => remote.deleteUser(id);
}
```

### 2. Bloc Layer

> **Note:** The examples below use plain `sealed class` Events/States to illustrate the Query/Mutation split. The canonical implementation used in this project is the **Freezed** version in the [Freezed for Models & Bloc](#freezed-for-models--bloc-eventsstates) section further down — Events as a Freezed union, States as a **single Freezed class per Bloc with an `enum status` field**, and `if / else if` checks (on `state.status`) instead of `.when()`.

#### Query Bloc (read-only)

```dart
// user_query_event.dart
sealed class UserQueryEvent {}
class FetchUsers extends UserQueryEvent {}
class RefreshUsers extends UserQueryEvent {}

// user_query_state.dart
sealed class UserQueryState {}
class UserQueryInitial extends UserQueryState {}
class UserQueryLoading extends UserQueryState {}
class UserQueryLoaded extends UserQueryState {
  final List<User> users;
  UserQueryLoaded(this.users);
}
class UserQueryError extends UserQueryState {
  final String message;
  UserQueryError(this.message);
}

// user_query_bloc.dart
class UserQueryBloc extends Bloc<UserQueryEvent, UserQueryState> {
  final UserRepository repository;

  UserQueryBloc(this.repository) : super(UserQueryInitial()) {
    on<FetchUsers>(_onFetch);
    on<RefreshUsers>(_onFetch);
  }

  Future<void> _onFetch(UserQueryEvent event, Emitter<UserQueryState> emit) async {
    emit(UserQueryLoading());
    try {
      final users = await repository.fetchUsers();
      emit(UserQueryLoaded(users));
    } catch (e) {
      emit(UserQueryError(e.toString()));
    }
  }
}
```

#### Mutation Bloc (write-only)

```dart
// user_mutation_event.dart
sealed class UserMutationEvent {}
class SubmitCreateUser extends UserMutationEvent {
  final UserInput input;
  SubmitCreateUser(this.input);
}
class SubmitDeleteUser extends UserMutationEvent {
  final String id;
  SubmitDeleteUser(this.id);
}

// user_mutation_state.dart
sealed class UserMutationState {}
class UserMutationIdle extends UserMutationState {}
class UserMutationInProgress extends UserMutationState {}
class UserMutationSuccess extends UserMutationState {}
class UserMutationFailure extends UserMutationState {
  final String message;
  UserMutationFailure(this.message);
}

// user_mutation_bloc.dart
class UserMutationBloc extends Bloc<UserMutationEvent, UserMutationState> {
  final UserRepository repository;

  UserMutationBloc(this.repository) : super(UserMutationIdle()) {
    on<SubmitCreateUser>(_onCreate);
    on<SubmitDeleteUser>(_onDelete);
  }

  Future<void> _onCreate(SubmitCreateUser event, Emitter<UserMutationState> emit) async {
    emit(UserMutationInProgress());
    try {
      await repository.createUser(event.input);
      emit(UserMutationSuccess());
    } catch (e) {
      emit(UserMutationFailure(e.toString()));
    }
  }

  Future<void> _onDelete(SubmitDeleteUser event, Emitter<UserMutationState> emit) async {
    emit(UserMutationInProgress());
    try {
      await repository.deleteUser(event.id);
      emit(UserMutationSuccess());
    } catch (e) {
      emit(UserMutationFailure(e.toString()));
    }
  }
}
```

### 3. UI Layer

- Only depends on Bloc (via `BlocProvider` / `context.read` / `BlocBuilder` / `BlocListener`).
- Never imports Repository or data sources.
- Listens to **Mutation Bloc** for success/failure (snackbars, dialogs), and on success dispatches an event to **Query Bloc** to refresh.

```dart
class UserPage extends StatelessWidget {
  const UserPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<UserQueryBloc>()..add(FetchUsers())),
        BlocProvider(create: (_) => sl<UserMutationBloc>()),
      ],
      child: BlocListener<UserMutationBloc, UserMutationState>(
        listener: (context, state) {
          if (state is UserMutationSuccess) {
            context.read<UserQueryBloc>().add(RefreshUsers());
            ScaffoldMessenger.of(context)
                .showSnackBar(const SnackBar(content: Text('Saved!')));
          } else if (state is UserMutationFailure) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(state.message)));
          }
        },
        child: BlocBuilder<UserQueryBloc, UserQueryState>(
          builder: (context, state) {
            if (state is UserQueryLoading) return const CircularProgressIndicator();
            if (state is UserQueryLoaded) return UserListView(users: state.users);
            if (state is UserQueryError) return Text(state.message);
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}
```

---

## Shared Reusable Widgets

To keep the UI layer consistent and DRY, common widgets (buttons, form fields, loaders, error views) live in `presentation/shared/widgets/` and are reused across every feature. **Feature pages never build raw `ElevatedButton` / `TextFormField` directly** — they use the shared wrappers so styling, validation, and loading behavior stay consistent app-wide.

### AppButton

Wraps a button with a built-in loading state, so it can be driven directly by a Mutation Bloc's state.

```dart
class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isOutlined;

  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.isOutlined = false,
  });

  @override
  Widget build(BuildContext context) {
    final child = isLoading
        ? const SizedBox(
            height: 18,
            width: 18,
            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
          )
        : Text(label);

    if (isOutlined) {
      return OutlinedButton(
        onPressed: isLoading ? null : onPressed,
        child: child,
      );
    }
    return ElevatedButton(
      onPressed: isLoading ? null : onPressed,
      child: child,
    );
  }
}
```

### AppTextFormField (built on `reactive_forms`)

This app uses **`reactive_forms`** for all forms — never Flutter's raw `Form` + `GlobalKey<FormState>` + `TextEditingController` + `setState` combo. Forms are modeled as a `FormGroup` (usually built inside the Mutation Bloc or a form-model class next to it), and widgets bind to it reactively.

```yaml
dependencies:
  reactive_forms: ^17.0.1
```

```dart
class AppTextFormField extends StatelessWidget {
  final String formControlName;
  final String label;
  final bool obscureText;
  final TextInputType keyboardType;
  final Map<String, String Function(Object)>? validationMessages;

  const AppTextFormField({
    super.key,
    required this.formControlName,
    required this.label,
    this.obscureText = false,
    this.keyboardType = TextInputType.text,
    this.validationMessages,
  });

  @override
  Widget build(BuildContext context) {
    return ReactiveTextField<String>(
      formControlName: formControlName,
      obscureText: obscureText,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      validationMessages: validationMessages ??
          {
            ValidationMessage.required: (_) => 'Required',
            ValidationMessage.email: (_) => 'Invalid email',
          },
    );
  }
}
```

### Using them together in a Mutation form

The `FormGroup` is defined once, `ReactiveForm` wraps the widget tree, and `AppButton`'s `isLoading` is still driven directly by the Mutation Bloc's `status` enum.

The `FormGroup` must be created **once** and disposed properly — never as a field on a `StatelessWidget` (that recreates it every rebuild and leaks it, since nothing ever calls `.dispose()`). Use a `StatefulWidget`:

```dart
class CreateUserForm extends StatefulWidget {
  const CreateUserForm({super.key});

  @override
  State<CreateUserForm> createState() => _CreateUserFormState();
}

class _CreateUserFormState extends State<CreateUserForm> {
  late final FormGroup form;

  @override
  void initState() {
    super.initState();
    form = FormGroup({
      'name': FormControl<String>(validators: [Validators.required]),
      'email': FormControl<String>(validators: [Validators.required, Validators.email]),
    });
  }

  @override
  void dispose() {
    form.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ReactiveForm(
      formGroup: form,
      child: BlocBuilder<UserMutationBloc, UserMutationState>(
        builder: (context, state) {
          final isSubmitting = state.status == UserMutationStatus.inProgress;

          return Column(
            children: [
              const AppTextFormField(formControlName: 'name', label: 'Name'),
              const SizedBox(height: 12),
              const AppTextFormField(
                formControlName: 'email',
                label: 'Email',
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 16),
              ReactiveFormConsumer(
                builder: (context, form, child) {
                  return AppButton(
                    label: 'Create User',
                    isLoading: isSubmitting,
                    onPressed: form.valid
                        ? () {
                            final value = form.value;
                            context.read<UserMutationBloc>().add(
                                  UserMutationEvent.submitCreateUser(
                                    UserInput(
                                      name: value['name'] as String,
                                      email: value['email'] as String,
                                    ),
                                  ),
                                );
                          }
                        : null,
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}
```

> `ReactiveForm` itself does **not** dispose the `FormGroup` for you — that ownership is explicit and manual, same as a `TextEditingController`. If the `FormGroup` is instead built by a Bloc (see below) rather than the widget, the Bloc's `close()` override is where it gets disposed.

`AppButton`'s `onPressed` is `null` (and thus disabled) whenever the form is invalid, via `form.valid` — no manual per-field validation calls needed.

### Widget Rules

1. Any widget used in **2+ features** must move to `presentation/shared/widgets/`.
2. Shared widgets **never** import Bloc, Repository, or feature-specific models — they only take primitives, callbacks, and widgets as parameters. This keeps them fully reusable and easy to unit/golden test in isolation.
3. Naming convention: prefix all shared widgets with `App` (e.g. `AppButton`, `AppTextFormField`, `AppLoadingIndicator`) to distinguish from Flutter's built-ins at a glance.
4. Loading/disabled states for buttons should be driven by Bloc state (`isLoading: state.status == XxxStatus.inProgress`), not local `setState`.
5. **All forms use `reactive_forms`** (`FormGroup` / `FormControl` / `ReactiveForm` / `ReactiveTextField`) — never Flutter's raw `Form` + `GlobalKey<FormState>` + `TextEditingController` + manual `validator` callbacks. Submit-button enablement is driven by `form.valid`, not manual validation calls.
6. **Every `FormGroup` must be built in `initState` (or a Bloc/controller with an equivalent lifecycle) and explicitly disposed via `form.dispose()`** — never instantiated as a bare field on a `StatelessWidget`, which recreates it on every rebuild and never releases it.

---

## Routing (go_router)

All navigation goes through **`go_router`** with a single centralized route table. No screen ever calls `Navigator.push(MaterialPageRoute(...))` directly — this keeps routes deep-linkable, testable, and decoupled from the widget tree.

### Route Names & Paths

Keep names and paths as constants — never hardcode strings inline when navigating.

```dart
// route_names.dart
abstract class RouteNames {
  static const home = 'home';
  static const userList = 'userList';
  static const userDetail = 'userDetail';
  static const userCreate = 'userCreate';
}

// route_paths.dart
abstract class RoutePaths {
  static const home = '/';
  static const userList = '/users';
  static const userDetail = '/users/:id';
  static const userCreate = '/users/create';
}
```

### Router Configuration

Each page route provides its own Bloc(s) scoped to that route — the **Bloc's lifetime matches the route's lifetime**. This mirrors the same Repo → Bloc → UI rule: `go_router` only ever touches the `presentation/` layer (pages), never Repository or data sources directly.

```dart
// app_router.dart
final GoRouter appRouter = GoRouter(
  initialLocation: RoutePaths.home,
  debugLogDiagnostics: true,
  redirect: (context, state) {
    final authBloc = sl<AuthQueryBloc>();
    final isLoggedIn = authBloc.state.status == AuthQueryStatus.authenticated;
    final isGoingToLogin = state.matchedLocation == RoutePaths.home;

    if (!isLoggedIn && !isGoingToLogin) return RoutePaths.home;
    return null; // no redirect
  },
  routes: [
    GoRoute(
      name: RouteNames.home,
      path: RoutePaths.home,
      builder: (context, state) => const HomePage(),
    ),
    GoRoute(
      name: RouteNames.userList,
      path: RoutePaths.userList,
      builder: (context, state) => MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => sl<UserQueryBloc>()..add(FetchUsers())),
          BlocProvider(create: (_) => sl<UserMutationBloc>()),
        ],
        child: const UserPage(),
      ),
      routes: [
        GoRoute(
          name: RouteNames.userDetail,
          path: ':id', // resolves to /users/:id
          builder: (context, state) {
            final userId = state.pathParameters['id']!;
            return BlocProvider(
              create: (_) => sl<UserQueryBloc>()..add(FetchUserById(userId)),
              child: UserDetailPage(userId: userId),
            );
          },
        ),
        GoRoute(
          name: RouteNames.userCreate,
          path: 'create', // resolves to /users/create
          builder: (context, state) => BlocProvider(
            create: (_) => sl<UserMutationBloc>(),
            child: const CreateUserPage(),
          ),
        ),
      ],
    ),
  ],
  errorBuilder: (context, state) => const NotFoundPage(),
);
```

```dart
// main.dart
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      routerConfig: appRouter,
    );
  }
}
```

### Navigating

Always navigate by **route name**, never by hardcoded path string, so refactors don't silently break links.

```dart
// Push a new route (adds to stack)
context.pushNamed(RouteNames.userDetail, pathParameters: {'id': user.id});

// Go to a route (replaces stack — used after login, on tab switches, etc.)
context.goNamed(RouteNames.userList);

// Pop
context.pop();
```

On successful mutation, navigate away from the UI layer only — after the Mutation Bloc reports success, via `BlocListener`:

```dart
BlocListener<UserMutationBloc, UserMutationState>(
  listener: (context, state) {
    if (state is UserMutationSuccess) {
      context.read<UserQueryBloc>().add(RefreshUsers());
      context.goNamed(RouteNames.userList);
    }
  },
  child: const CreateUserForm(),
)
```

### Routing Rules

1. **`go_router` is configured once**, in `core/router/app_router.dart`. No feature defines its own `MaterialPageRoute` or ad-hoc `Navigator` calls.
2. **Route names and paths are constants** (`RouteNames`, `RoutePaths`) — no magic strings in `context.pushNamed(...)` calls anywhere in the app.
3. **Each route's `builder` wires the Bloc(s) needed by that page** via `BlocProvider`/`MultiBlocProvider`, keeping Bloc lifetime tied to route lifetime — Blocs are not created inside the page widgets themselves.
4. **Auth/permission checks happen in `redirect`**, driven by reading Bloc state (e.g. an `AuthQueryBloc`) — never by conditionally building widgets inside a page.
5. **Navigation triggered by a Mutation result happens in a `BlocListener`**, never inside the Bloc itself (Blocs must stay UI-framework-agnostic and must never import `go_router`).
6. **Deep-linkable screens must use path parameters** (`:id`) rather than only passing objects via `extra`, so links work after app restarts/cold starts.
7. **The router owns every navigator.** The security gate is the outer `ShellRoute`, so the lock screen covers every page, sheet and dialog. Never add a `Navigator` widget above or beside the router: Android's predictive Back uses the last navigator that reported, and an extra one makes Back close the app.
8. **Sheets and dialogs open through `showAdaptivePopup` / `showAppConfirmDialog`**, which place them inside the gate. A popup closes itself with `Navigator.of(context).pop(result)`; `context.pop()` closes whatever is on top, which may be a password prompt.
9. **System Back does what the on-screen Back does.** A screen with steps of its own (setup, account review, import review) wraps them in `PopScope`. Only Codes, with nothing open, leaves the app.

---

## Freezed for Models & Bloc (Events/States)

The app uses **`freezed`** to generate immutable data classes for:

- **Models** (in `data/<feature>/models/`)
- **Bloc Events** (in `presentation/<feature>/bloc/query|mutation/`)
- **Bloc States** (in `presentation/<feature>/bloc/query|mutation/`)

**Important:** even though `freezed` generates a `.when()` / `.maybeWhen()` API for union types, **this codebase does not use `.when()` / `.maybeWhen()` for state checks.** Always use plain `if / else if` with `is` type checks instead. This keeps state-handling code consistent with how you'd read/debug it (early returns, easy breakpoints, no giant nested closures) and avoids forcing every case to be handled inline in the same expression.

### Dependencies

```yaml
dependencies:
  freezed_annotation: ^2.4.4
  json_annotation: ^4.9.0

dev_dependencies:
  build_runner: ^2.4.13
  freezed: ^2.5.7
  json_serializable: ^6.9.0
```

### Model (Freezed)

```dart
// data/user/models/user.dart
import 'package:freezed_annotation/freezed_annotation.dart';

part 'user.freezed.dart';
part 'user.g.dart';

@freezed
class User with _$User {
  const factory User({
    required String id,
    required String name,
    required String email,
  }) = _User;

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);
}

@freezed
class UserInput with _$UserInput {
  const factory UserInput({
    required String name,
    required String email,
  }) = _UserInput;

  factory UserInput.fromJson(Map<String, dynamic> json) => _$UserInputFromJson(json);
}
```

Repository signatures stay exactly the same — they just now use the freezed model:

```dart
abstract class UserRepository {
  Future<List<User>> fetchUsers();
  Future<User> createUser(UserInput input);
  Future<void> deleteUser(String id);
}
```

### Query State — single Freezed class + enum status

Instead of a union type with one factory per state, the State is a **single Freezed class holding an enum `status`** plus whatever data/error fields it needs. This avoids generating a new subclass per state and keeps all fields visible in one place (easy to add fields like `isRefreshing` later without touching every branch).

```dart
// user_query_state.dart
import 'package:freezed_annotation/freezed_annotation.dart';
import '../../../../data/user/models/user.dart';

part 'user_query_state.freezed.dart';

enum UserQueryStatus { initial, loading, loaded, error }

@freezed
class UserQueryState with _$UserQueryState {
  const factory UserQueryState({
    @Default(UserQueryStatus.initial) UserQueryStatus status,
    @Default([]) List<User> users,
    String? errorMessage,
  }) = _UserQueryState;
}
```

```dart
// user_query_bloc.dart
class UserQueryBloc extends Bloc<UserQueryEvent, UserQueryState> {
  final UserRepository repository;

  UserQueryBloc(this.repository) : super(const UserQueryState()) {
    on<FetchUsers>(_onFetch);
    on<RefreshUsers>(_onFetch);
  }

  Future<void> _onFetch(UserQueryEvent event, Emitter<UserQueryState> emit) async {
    emit(state.copyWith(status: UserQueryStatus.loading));
    try {
      final users = await repository.fetchUsers();
      emit(state.copyWith(status: UserQueryStatus.loaded, users: users));
    } catch (e) {
      emit(state.copyWith(status: UserQueryStatus.error, errorMessage: e.toString()));
    }
  }
}
```

### Mutation State — single Freezed class + enum status

```dart
// user_mutation_state.dart
import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_mutation_state.freezed.dart';

enum UserMutationStatus { idle, inProgress, success, failure }

@freezed
class UserMutationState with _$UserMutationState {
  const factory UserMutationState({
    @Default(UserMutationStatus.idle) UserMutationStatus status,
    String? errorMessage,
  }) = _UserMutationState;
}
```

```dart
// user_mutation_bloc.dart
class UserMutationBloc extends Bloc<UserMutationEvent, UserMutationState> {
  final UserRepository repository;

  UserMutationBloc(this.repository) : super(const UserMutationState()) {
    on<SubmitCreateUser>(_onCreate);
    on<SubmitDeleteUser>(_onDelete);
  }

  Future<void> _onCreate(SubmitCreateUser event, Emitter<UserMutationState> emit) async {
    emit(state.copyWith(status: UserMutationStatus.inProgress));
    try {
      await repository.createUser(event.input);
      emit(state.copyWith(status: UserMutationStatus.success));
    } catch (e) {
      emit(state.copyWith(status: UserMutationStatus.failure, errorMessage: e.toString()));
    }
  }

  Future<void> _onDelete(SubmitDeleteUser event, Emitter<UserMutationState> emit) async {
    emit(state.copyWith(status: UserMutationStatus.inProgress));
    try {
      await repository.deleteUser(event.id);
      emit(state.copyWith(status: UserMutationStatus.success));
    } catch (e) {
      emit(state.copyWith(status: UserMutationStatus.failure, errorMessage: e.toString()));
    }
  }
}
```

> **Events** still use the Freezed union pattern (`UserQueryEvent.fetchUsers()`, `UserMutationEvent.submitCreateUser(input)`) shown earlier — the "single class + enum" pattern applies to **State only**, since events are one-shot instructions dispatched to the Bloc, not something the UI branches on repeatedly.

### UI: use `if / else if` comparing `state.status`, never `.when()`

```dart
// ✅ CORRECT — if/else on the enum status field
BlocBuilder<UserQueryBloc, UserQueryState>(
  builder: (context, state) {
    if (state.status == UserQueryStatus.loading) {
      return const AppLoadingIndicator();
    } else if (state.status == UserQueryStatus.loaded) {
      return UserListView(users: state.users);
    } else if (state.status == UserQueryStatus.error) {
      return AppErrorView(message: state.errorMessage ?? 'Something went wrong');
    } else {
      return const SizedBox.shrink(); // initial
    }
  },
)
```

```dart
BlocListener<UserMutationBloc, UserMutationState>(
  listener: (context, state) {
    if (state.status == UserMutationStatus.success) {
      context.read<UserQueryBloc>().add(const UserQueryEvent.refreshUsers());
      context.goNamed(RouteNames.userList);
    } else if (state.status == UserMutationStatus.failure) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(state.errorMessage ?? 'Failed')));
    }
  },
  child: const CreateUserForm(),
)
```

Button loading binding becomes a direct enum comparison too:

```dart
AppButton(
  label: 'Create User',
  isLoading: state.status == UserMutationStatus.inProgress,
  onPressed: () { /* ... */ },
)
```

### Freezed Rules

1. Models and Bloc Events use `@freezed` classes/unions as shown above.
2. **Bloc States are a single `@freezed` class per Bloc with an `enum status` field** (e.g. `UserQueryStatus { initial, loading, loaded, error }`) plus whatever data/error fields that Bloc needs — not one factory constructor per state.
3. State transitions are done via `state.copyWith(status: ..., ...)`, keeping unrelated fields (like previously loaded `users`) intact across transitions (e.g. showing stale list data while `status == loading` during a refresh).
4. **Never call `.when()`, `.maybeWhen()`, `.map()`, or `.maybeMap()`** anywhere in the app. Always check with `if (state.status == SomeStatus.x)` / `else if` for States, and `if (event is SomeEvent)` / `else if` in the rare case an Event union needs branching outside the Bloc's `on<Event>()` handlers.
5. Run `dart run build_runner build --delete-conflicting-outputs` after changing any `@freezed` class to regenerate `.freezed.dart` / `.g.dart` files.
6. Freezed models used for JSON (API request/response) also implement `fromJson`/`toJson` via `json_serializable`, as shown above.

---

## Rules (Strictly Enforced)

1. **Repository is UI/Bloc-agnostic.** No `Emitter`, no `State`/`Event` imports in `data/` or `domain/`.
2. **UI never imports `data/` or `domain/` repository classes.** Only `presentation/bloc/`.
3. **One Bloc = one responsibility.** Never mix a fetch-list flow and a submit-form flow in the same Bloc.
4. **Query Bloc never mutates data.** No create/update/delete event handlers inside it.
5. **Mutation Bloc never exposes list/detail data as state.** Its state only reflects submission status (`Idle / InProgress / Success / Failure`), not the domain data itself.
6. **Cross-Bloc communication happens only through the UI (BlocListener) or an event bus**, not by Blocs calling each other directly.
7. **Dependency direction is always one-way:** `Repository → Bloc → UI`. No back-references.
8. **Each feature folder is self-contained**: its own `query/`, `mutation/`, `pages/`, `widgets/`.
9. **Reusable UI (buttons, form fields, loaders, error views) lives only in `presentation/shared/widgets/`** and must stay Bloc/Repository-agnostic — no direct calls to feature Blocs from inside a shared widget.
10. **All navigation goes through the centralized `go_router` config** using named routes — no `Navigator.push(MaterialPageRoute(...))` and no Blocs importing `go_router` directly.
11. **Models and Bloc Events are `@freezed` classes/unions; Bloc States are a single `@freezed` class per Bloc with an `enum status` field** (not one factory per state) — state checks always use `if / else if` comparing `state.status`, never `.when()` / `.maybeWhen()` / `.map()` / `.maybeMap()`.
12. **All forms are built with `reactive_forms`** (`FormGroup`, `FormControl`, `ReactiveForm`, `ReactiveTextField`) — raw `Form`, `GlobalKey<FormState>`, `TextEditingController`, and manual `validator` callbacks are not used anywhere in the app.
13. **Every `FormGroup` is created in `initState` and disposed in `dispose()`** (or by the owning Bloc's `close()` if the Bloc owns it) — never left as an undisposed `StatelessWidget` field.
14. **Check the codebase before choosing a DI approach.** If Blocs/Repositories are already being wired via Flutter Bloc's own provider mechanism (`RepositoryProvider`, `MultiRepositoryProvider`, `BlocProvider`, `MultiBlocProvider` in the widget tree), **keep using that — do not introduce `get_it`.** Only reach for `get_it` (manual registration only, no `injectable` code generation) if the project has no existing DI convention (e.g. a fresh app, or one with dependencies constructed ad hoc with no consistent pattern). Never mix both approaches in the same app.

---

## Dependency Injection

**Before wiring a new feature, check how the existing codebase does DI and follow that convention. Don't add a second DI mechanism.**

- If the app **already provides Repositories/Blocs via `RepositoryProvider` / `BlocProvider` (Bloc's own provider-based DI)** in the widget tree, keep using that pattern — do not introduce `get_it`.
- Only use `get_it` if the codebase **has no existing DI convention** (e.g. a brand-new app, or dependencies currently constructed ad hoc). Manual registration only — no `injectable` code generation.
- **Never mix both** in the same app — pick one and use it consistently across all features.

### Option A — Bloc-native DI (`RepositoryProvider` / `BlocProvider`) — preferred if already in use

Wire the Repository once near the app root (or a feature's sub-tree) and let Blocs pull it via `context.read<T>()`:

```dart
// main.dart or a feature's entry widget
MultiRepositoryProvider(
  providers: [
    RepositoryProvider<UserRepository>(
      create: (_) => UserRepositoryImpl(UserRemoteDataSourceImpl(httpClient)),
    ),
  ],
  child: MultiBlocProvider(
    providers: [
      BlocProvider<UserQueryBloc>(
        create: (context) => UserQueryBloc(context.read<UserRepository>()),
      ),
      BlocProvider<UserMutationBloc>(
        create: (context) => UserMutationBloc(context.read<UserRepository>()),
      ),
    ],
    child: const UserPage(),
  ),
)
```

No service locator, no globals — dependencies flow down the widget tree and are scoped to wherever they're provided (app-wide in `main.dart`, or feature-local inside a feature's page for narrower scope/easier testing).

### Option B — `get_it` — only if the codebase has no existing DI convention

```dart
final sl = GetIt.instance;

void setupLocator() {
  sl.registerLazySingleton<UserRemoteDataSource>(() => UserRemoteDataSourceImpl(sl()));
  sl.registerLazySingleton<UserRepository>(() => UserRepositoryImpl(sl()));

  sl.registerFactory(() => UserQueryBloc(sl()));
  sl.registerFactory(() => UserMutationBloc(sl()));
}
```

Then provide the already-registered Blocs to the widget tree as usual:

```dart
BlocProvider<UserQueryBloc>(create: (_) => sl<UserQueryBloc>())
```

---

## Testing Strategy

| Layer | Test Type | Mocks |
|---|---|---|
| Repository | Unit test | Mock data sources |
| Query Bloc | `bloc_test` | Mock Repository, assert state sequence `[Loading, Loaded]` |
| Mutation Bloc | `bloc_test` | Mock Repository, assert state sequence `[InProgress, Success/Failure]` |
| UI | Widget test | `MockBloc` via `bloc_test`'s `MockBloc` / provide fake Blocs |

---

## Summary Diagram

```
┌─────────────┐        ┌──────────────────┐        ┌───────────┐
│ Repository  │ -----> │  UserQueryBloc    │ -----> │    UI     │
│ (fetch/get) │        │  (Loading/Loaded) │        │ (BlocBuilder)
└─────────────┘        └──────────────────┘        └───────────┘

┌─────────────┐        ┌──────────────────────┐    ┌───────────┐
│ Repository  │ -----> │  UserMutationBloc     │ -> │    UI     │
│ (create/    │        │  (Idle/InProgress/    │    │(BlocListener)
│  update/    │        │   Success/Failure)     │    └───────────┘
│  delete)    │        └──────────────────────┘
└─────────────┘
```

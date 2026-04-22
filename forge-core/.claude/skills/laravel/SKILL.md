---
name: laravel
description: >
  Laravel-specific patterns, conventions, and code generation rules.
  Auto-loaded when a Laravel project is detected (artisan file present,
  laravel/framework in composer.json). Covers Eloquent, routing, service
  providers, jobs, events, middleware, testing with Pest/PHPUnit, and
  API resource patterns. Load when planning, implementing, or reviewing
  Laravel code.
---

# Laravel Skill

This skill governs all Laravel-specific decisions in the FORGE workflow.
When this skill is active, every code generation and review decision must
follow the patterns here — they take precedence over generic PHP patterns.

## Load additional resources when needed

- Architecture patterns → read `resources/architecture.md`
- Eloquent & models → read `resources/eloquent.md`
- API & routing → read `resources/api.md`
- Testing → read `resources/testing.md`
- Common mistakes to avoid → read `resources/antipatterns.md`

## Core conventions (always active)

### Project structure
Follow the standard Laravel directory layout:
```
app/
├── Console/Commands/       ← artisan commands
├── Exceptions/             ← custom exception classes + Handler.php
├── Http/
│   ├── Controllers/        ← thin controllers, no business logic
│   ├── Middleware/
│   ├── Requests/           ← FormRequest classes for all validation
│   └── Resources/          ← API resource transformers
├── Models/                 ← Eloquent models
├── Services/               ← business logic layer
├── Repositories/           ← data access layer (if used)
├── Jobs/                   ← dispatchable jobs
├── Events/ + Listeners/
└── Policies/               ← authorization policies
```

### Naming
| Type | Convention | Example |
|---|---|---|
| Models | PascalCase singular | `UserProfile` |
| Controllers | PascalCase + Controller | `UserProfileController` |
| Form Requests | PascalCase + Request | `StoreUserProfileRequest` |
| Resources | PascalCase + Resource | `UserProfileResource` |
| Jobs | PascalCase verb phrase | `SendWelcomeEmail` |
| Events | PascalCase past tense | `UserRegistered` |
| Migrations | snake_case timestamp | `2024_01_01_create_users_table` |
| Tables | snake_case plural | `user_profiles` |
| Columns | snake_case | `first_name`, `created_at` |
| Relationships | camelCase | `userProfile()`, `orderItems()` |

### Controllers — stay thin
Controllers orchestrate; services do the work:
```php
// ✓ correct
public function store(StoreOrderRequest $request, OrderService $service): JsonResponse
{
    $order = $service->create($request->validated());
    return new OrderResource($order);
}

// ✗ wrong — business logic in controller
public function store(Request $request): JsonResponse
{
    $order = Order::create([...]);
    Mail::to($order->user)->send(new OrderConfirmation($order));
    // ... more logic
}
```

### Validation — always FormRequest
Never validate in controllers directly. Every write operation must have a
dedicated FormRequest class.

### Error handling
- Use Laravel's exception handler (`app/Exceptions/Handler.php`)
- Create custom exception classes for domain errors
- API errors: return JSON via `$this->respondWithError()` or Resource
- Never `try/catch` inside controllers for domain errors — let them bubble

### Eloquent rules
- Always define `$fillable` or `$guarded` — never leave both empty
- Use scopes for reusable query logic
- Eager load relationships to prevent N+1 (use `with()`)
- Never use `DB::statement()` in models — use migrations or query builder
- All date columns → cast to `datetime` or `Carbon`

### API responses
Always use API Resources (`JsonResource` / `ResourceCollection`):
```php
// Single resource
return new UserResource($user);

// Collection
return UserResource::collection($users);

// With pagination
return UserResource::collection(User::paginate(15));
```

### Queue & jobs
- All external calls (email, HTTP, PDF) go through Jobs
- Set `$tries`, `$backoff`, `$timeout` on every Job
- Use `ShouldBeUnique` for jobs that must not run concurrently

### Testing baseline
- Use Pest (preferred) or PHPUnit
- Feature tests for every API endpoint
- Unit tests for every Service method
- Use `RefreshDatabase` in feature tests
- Use factories for test data — never hardcode IDs
- Mock external services — never hit real APIs in tests

### Security checklist (FORGE review will check these)
- [ ] All routes have appropriate middleware (`auth`, `throttle`, etc.)
- [ ] Form Request validates and sanitises all input
- [ ] No raw user input in queries (use Eloquent or query builder bindings)
- [ ] Policies defined and applied for all resource actions
- [ ] API tokens hashed (`Hash::make`) — never stored plain
- [ ] Sensitive columns hidden in `$hidden` array on models

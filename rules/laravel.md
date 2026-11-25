---
paths:
  - "**/*.php"
  - "**/composer.json"
  - "**/composer.lock"
---

In Laravel projects:

- Create files with `php artisan make:*` (models, migrations, controllers, requests, policies, jobs, events, listeners, tests, factories, seeders; `make:model -mfs` for related files). Check `php artisan list make` for package-provided generators. Add packages with `composer require`.
- Call `env()` only inside `config/*.php`; everywhere else read `config()`. Once config is cached, `.env` is no longer loaded and `env()` returns null for values that lived only there.
- When a loop, collection, resource, or view touches a relation, eager-load it with `with()` / `load()`. No N+1 queries.
- Validate controller-action input in a Form Request (`make:request`), not inline. Livewire/Filament use their own validation (`#[Validate]`, `$this->validate()`).

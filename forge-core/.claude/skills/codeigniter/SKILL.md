---
name: codeigniter
description: >
  CodeIgniter-specific patterns for CI3 and CI4 projects. Auto-loaded when
  CodeIgniter is detected (codeigniter/framework in composer.json, or legacy
  system/ folder). Covers MVC structure, routing, models, form validation,
  database query builder, helpers, libraries, and testing. Load when planning,
  implementing, or reviewing CodeIgniter code.
---

# CodeIgniter Skill

This skill governs all CodeIgniter-specific decisions in the FORGE workflow.
CI3 and CI4 differ significantly — check which version is in use before
generating any code.

## Check CI version first

```!
cat composer.json 2>/dev/null | grep -E 'codeigniter' | head -3
# OR for legacy CI3:
head -5 system/core/CodeIgniter.php 2>/dev/null | grep -i version
```

## Load additional resources when needed

- CI4 patterns → read `resources/ci4-patterns.md`
- CI3 patterns → read `resources/ci3-patterns.md`
- Database & query builder → read `resources/database.md`
- Security patterns → read `resources/security.md`

## Core conventions (both CI3 and CI4)

### Naming
| Type | Convention | Example |
|---|---|---|
| Controllers | PascalCase | `UserProfile` (CI3), `UserProfile` (CI4) |
| Models | PascalCase + Model suffix | `UserModel` |
| Views | snake_case | `user_profile_view.php` |
| Helpers | snake_case + _helper | `form_helper.php` |
| Libraries | PascalCase | `EmailService.php` |
| DB tables | snake_case plural | `user_profiles` |
| DB columns | snake_case | `first_name` |
| Routes | kebab-case | `/user-profile/edit` |

### Controller rules
- Controllers handle HTTP only: validate input, call model/service, return view/response
- No business logic in controllers
- No direct DB queries in controllers — use models

### Model rules (CI4)
```php
class OrderModel extends Model
{
    protected $table      = 'orders';
    protected $primaryKey = 'id';
    protected $allowedFields = ['user_id', 'status', 'total_cents'];
    protected $useTimestamps = true;
    protected $validationRules = [
        'user_id' => 'required|integer',
        'status'  => 'required|in_list[pending,confirmed,shipped]',
    ];
    protected $useSoftDeletes = true;
}
```

### Validation — always use CI validation
Never validate manually with `if/isset` checks.
CI4: use `$this->validate()` with rules in model or controller.
CI3: use `$this->form_validation->set_rules()`.

### Error handling (CI4)
- Custom exceptions extend `\RuntimeException`
- API errors: return JSON with appropriate HTTP status code
- Use `Services::exceptions()` for centralized handling
- Never `die()` or `exit()` — use exceptions or return responses

### Security baseline (FORGE review will check)
- [ ] All user input passed through `$this->input->post()` / `$request->getPost()` (never `$_POST` directly)
- [ ] All output escaped with `esc()` (CI4) or `htmlspecialchars()` (CI3)
- [ ] CSRF protection enabled in config
- [ ] No raw queries with user input — use query builder bindings
- [ ] XSS filter enabled in config
- [ ] File uploads validated for type and size

### API responses (CI4)
Use the ResponseTrait:
```php
use CodeIgniter\API\ResponseTrait;

class OrderController extends BaseController
{
    use ResponseTrait;

    public function show(int $id): Response
    {
        $order = model(OrderModel::class)->find($id);
        if (!$order) return $this->failNotFound('Order not found');
        return $this->respond($order);
    }
}
```

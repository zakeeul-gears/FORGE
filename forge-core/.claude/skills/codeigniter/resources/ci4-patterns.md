# CodeIgniter 4 Patterns

## Directory structure
```
app/
├── Config/           ← all config files (App, Database, Routes, etc.)
├── Controllers/      ← thin HTTP handlers
├── Database/
│   ├── Migrations/   ← migration files
│   └── Seeds/        ← database seeders
├── Filters/          ← before/after filters (like middleware)
├── Libraries/        ← custom service classes
├── Models/           ← extend Model
└── Views/            ← .php view files or API responses
```

## Routing (CI4)
```php
// app/Config/Routes.php
$routes->group('api', ['namespace' => 'App\Controllers\Api'], function ($routes) {
    $routes->get('orders',           'OrderController::index');
    $routes->post('orders',          'OrderController::create');
    $routes->get('orders/(:num)',    'OrderController::show/$1');
    $routes->put('orders/(:num)',    'OrderController::update/$1');
    $routes->delete('orders/(:num)', 'OrderController::delete/$1');
});
```

## Migrations (CI4)
```php
class CreateOrdersTable extends Migration
{
    public function up(): void
    {
        $this->forge->addField([
            'id'          => ['type' => 'INT', 'unsigned' => true, 'auto_increment' => true],
            'user_id'     => ['type' => 'INT', 'unsigned' => true],
            'status'      => ['type' => 'VARCHAR', 'constraint' => 30, 'default' => 'pending'],
            'total_cents' => ['type' => 'INT', 'unsigned' => true],
            'created_at'  => ['type' => 'DATETIME', 'null' => true],
            'updated_at'  => ['type' => 'DATETIME', 'null' => true],
            'deleted_at'  => ['type' => 'DATETIME', 'null' => true],
        ]);
        $this->forge->addKey('id', true);
        $this->forge->addForeignKey('user_id', 'users', 'id', 'CASCADE', 'CASCADE');
        $this->forge->createTable('orders');
    }

    public function down(): void
    {
        $this->forge->dropTable('orders');
    }
}
```

## Filters (CI4 middleware equivalent)
```php
// app/Filters/AuthFilter.php
class AuthFilter implements FilterInterface
{
    public function before(RequestInterface $request, $arguments = null)
    {
        if (!auth()->loggedIn()) {
            return redirect()->to('/login');
        }
    }

    public function after(RequestInterface $request, ResponseInterface $response, $arguments = null) {}
}

// Register in app/Config/Filters.php
public array $aliases = [
    'auth' => AuthFilter::class,
];
```

## Service layer (CI4)
Use Libraries for business logic:
```php
// app/Libraries/OrderService.php
class OrderService
{
    protected OrderModel $orderModel;

    public function __construct()
    {
        $this->orderModel = model(OrderModel::class);
    }

    public function create(array $data): bool|string
    {
        return $this->orderModel->insert($data, true); // returns insert ID
    }
}
```

## CI4 antipatterns to catch in review
- Direct `$_POST`/`$_GET` use instead of `$request->getPost()`/`$request->getGet()`
- Unescaped output in views (`echo $var` instead of `echo esc($var)`)
- DB queries in controllers
- `$model->findAll()` on large tables without pagination
- Missing `$allowedFields` in model (mass assignment risk)
- `query()` with string-concatenated user input
- Disabled CSRF in config

# Laravel Architecture Patterns

## Service Layer

The service layer contains all business logic. Services are plain PHP classes
registered in the container via constructor injection.

```php
// app/Services/OrderService.php
class OrderService
{
    public function __construct(
        private readonly OrderRepository $orders,
        private readonly InventoryService $inventory,
    ) {}

    public function create(array $data): Order
    {
        DB::transaction(function () use ($data, &$order) {
            $this->inventory->reserve($data['items']);
            $order = $this->orders->create($data);
            OrderCreated::dispatch($order);
        });

        return $order;
    }
}
```

## Repository Pattern (optional, use when complex querying is needed)

```php
// app/Repositories/OrderRepository.php
class OrderRepository
{
    public function findWithItems(int $id): Order
    {
        return Order::with(['items.product', 'user'])
            ->findOrFail($id);
    }

    public function pendingOlderThan(int $hours): Collection
    {
        return Order::pending()
            ->where('created_at', '<', now()->subHours($hours))
            ->get();
    }
}
```

## Service Provider registration

Bind interfaces to implementations in `AppServiceProvider` or a dedicated provider:

```php
$this->app->bind(OrderRepositoryInterface::class, OrderRepository::class);
```

## Event-driven patterns

For side effects (emails, notifications, analytics), prefer Events over
calling services directly:

```php
// Dispatch from service
OrderCreated::dispatch($order);

// Listener handles the side effect
class SendOrderConfirmationEmail
{
    public function handle(OrderCreated $event): void
    {
        Mail::to($event->order->user)->queue(new OrderConfirmation($event->order));
    }
}
```

## Middleware patterns

Custom middleware for cross-cutting concerns:

```php
// app/Http/Middleware/EnsureTenantAccess.php
public function handle(Request $request, Closure $next): Response
{
    if (!$request->user()->belongsToTenant($request->route('tenant'))) {
        abort(403);
    }
    return $next($request);
}
```

## Config-driven feature flags

```php
// config/features.php
return [
    'new_checkout' => env('FEATURE_NEW_CHECKOUT', false),
];

// Usage
if (config('features.new_checkout')) { ... }
```

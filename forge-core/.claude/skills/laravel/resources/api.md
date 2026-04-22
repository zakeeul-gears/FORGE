# Laravel API Patterns

## Route definitions

```php
// routes/api.php — use resource routes where possible
Route::middleware(['auth:sanctum', 'throttle:api'])->group(function () {
    Route::apiResource('orders', OrderController::class);
    Route::post('orders/{order}/confirm', [OrderController::class, 'confirm'])
         ->middleware('can:confirm,order');
});
```

## API Resources

```php
class OrderResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id'           => $this->id,
            'status'       => $this->status,
            'total'        => $this->total,           // accessor, not raw cents
            'confirmed_at' => $this->confirmed_at?->toIso8601String(),
            'user'         => new UserResource($this->whenLoaded('user')),
            'items'        => OrderItemResource::collection($this->whenLoaded('items')),
        ];
    }
}
```

Always use `whenLoaded()` for relationships — never force-load inside resources.

## Form Requests

```php
class StoreOrderRequest extends FormRequest
{
    public function authorize(): bool
    {
        return $this->user()->can('create', Order::class);
    }

    public function rules(): array
    {
        return [
            'items'              => ['required', 'array', 'min:1'],
            'items.*.product_id' => ['required', 'integer', 'exists:products,id'],
            'items.*.quantity'   => ['required', 'integer', 'min:1', 'max:100'],
            'notes'              => ['nullable', 'string', 'max:500'],
        ];
    }
}
```

---

# Laravel Testing Patterns

## Feature test (Pest)

```php
it('creates an order for authenticated user', function () {
    $user    = User::factory()->create();
    $product = Product::factory()->inStock()->create();

    $response = actingAs($user)
        ->postJson('/api/orders', [
            'items' => [
                ['product_id' => $product->id, 'quantity' => 2],
            ],
        ]);

    $response->assertCreated()
             ->assertJsonPath('data.status', 'pending');

    expect(Order::count())->toBe(1);
});
```

## Unit test (Pest)

```php
it('calculates total from items', function () {
    $service = new OrderService(
        orders: mock(OrderRepository::class),
        inventory: mock(InventoryService::class),
    );

    $total = $service->calculateTotal([
        ['price_cents' => 1000, 'quantity' => 2],
        ['price_cents' => 500,  'quantity' => 1],
    ]);

    expect($total)->toBe(2500);
});
```

## Test rules
- `RefreshDatabase` on every feature test
- `WithoutMiddleware` only when explicitly testing middleware separately
- Mock external HTTP calls with `Http::fake()`
- Mock queued mail with `Mail::fake()`, `Queue::fake()`
- Assert queue dispatch: `Queue::assertPushed(SendWelcomeEmail::class)`

## Laravel antipatterns to catch in review
- Business logic in controllers
- `DB::statement()` with raw user input
- Missing `$fillable` / `$guarded` on models
- `Order::all()` without pagination on large tables
- `->get()` inside a loop (N+1)
- `env()` called outside config files
- `dd()`, `dump()`, `var_dump()` left in code
- Missing `->validated()` on FormRequest (using `->all()` instead)

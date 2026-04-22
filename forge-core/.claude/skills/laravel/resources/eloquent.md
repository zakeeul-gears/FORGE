# Laravel Eloquent Patterns

## Model baseline

```php
class Order extends Model
{
    use HasFactory, SoftDeletes;

    protected $fillable = ['user_id', 'status', 'total_cents', 'notes'];

    protected $hidden = ['internal_notes'];

    protected $casts = [
        'total_cents'  => 'integer',
        'confirmed_at' => 'datetime',
        'metadata'     => 'array',
    ];

    // Relationships
    public function user(): BelongsTo   { return $this->belongsTo(User::class); }
    public function items(): HasMany    { return $this->hasMany(OrderItem::class); }

    // Scopes
    public function scopePending(Builder $q): Builder
    {
        return $q->where('status', 'pending');
    }

    public function scopeForUser(Builder $q, int $userId): Builder
    {
        return $q->where('user_id', $userId);
    }

    // Accessors
    public function getTotalAttribute(): float
    {
        return $this->total_cents / 100;
    }
}
```

## Migrations

```php
Schema::create('orders', function (Blueprint $table) {
    $table->id();
    $table->foreignId('user_id')->constrained()->cascadeOnDelete();
    $table->string('status', 30)->default('pending')->index();
    $table->unsignedInteger('total_cents');
    $table->text('notes')->nullable();
    $table->timestamp('confirmed_at')->nullable();
    $table->timestamps();
    $table->softDeletes();
});
```

Migration rules:
- Always use `foreignId()->constrained()` for FK columns
- Set appropriate cascade behaviour (`cascadeOnDelete` or `nullOnDelete`)
- Add indexes for columns used in WHERE / ORDER BY / JOIN
- Never add nullable() without a reason documented in a comment
- Use `unsignedInteger` or `unsignedBigInteger` for monetary values stored as cents

## N+1 prevention

```php
// ✓ Always eager load
Order::with(['user', 'items.product'])->paginate(15);

// ✓ Lazy eager load when conditional
$orders->loadMissing('user');

// ✗ N+1 — never iterate and access a relationship without eager loading
foreach ($orders as $order) {
    echo $order->user->name; // N+1
}
```

## Factories

```php
class OrderFactory extends Factory
{
    public function definition(): array
    {
        return [
            'user_id'     => User::factory(),
            'status'      => fake()->randomElement(['pending', 'confirmed', 'shipped']),
            'total_cents' => fake()->numberBetween(1000, 100000),
        ];
    }

    public function pending(): static
    {
        return $this->state(['status' => 'pending']);
    }
}
```

Always define named states for common test scenarios.

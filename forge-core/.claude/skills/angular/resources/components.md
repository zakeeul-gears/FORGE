# Angular Component Patterns

## Standalone component (Angular 14+, preferred)

```typescript
// order-list.component.ts
@Component({
  selector: 'app-order-list',
  standalone: true,
  imports: [CommonModule, RouterModule, OrderCardComponent],
  changeDetection: ChangeDetectionStrategy.OnPush,
  template: `
    <div class="order-list">
      @if (orders$ | async; as orders) {
        @for (order of orders; track order.id) {
          <app-order-card [order]="order" (cancelled)="onCancel($event)" />
        }
      } @else {
        <p>Loading...</p>
      }
    </div>
  `
})
export class OrderListComponent implements OnInit {
  orders$ = this.orderService.getOrders();

  constructor(private orderService: OrderService) {}

  onCancel(orderId: number): void {
    this.orderService.cancel(orderId).subscribe();
  }
}
```

## Signal-based component (Angular 16+)

```typescript
@Component({
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  template: `
    <p>Total: {{ total() }}</p>
    <button (click)="increment()">+</button>
  `
})
export class CounterComponent {
  count = signal(0);
  total = computed(() => this.count() * 1.2);

  increment() { this.count.update(v => v + 1); }
}
```

## Smart vs Dumb components

**Smart (container) component**: connects to services, manages state, owns routing
**Dumb (presentational) component**: inputs/outputs only, no service injection

```typescript
// Smart — injects service, owns state
@Component({ selector: 'app-order-page', ... })
export class OrderPageComponent {
  orders$ = this.orderService.getOrders();
  constructor(private orderService: OrderService) {}
}

// Dumb — pure display
@Component({ selector: 'app-order-card', ... })
export class OrderCardComponent {
  @Input({ required: true }) order!: Order;
  @Output() cancelled = new EventEmitter<number>();
}
```

## Template best practices

```html
<!-- ✓ trackBy prevents full list re-render -->
<li *ngFor="let item of items; trackBy: trackById">

<!-- ✓ async pipe — auto-unsubscribes -->
<div *ngIf="orders$ | async as orders">

<!-- ✓ Angular 17 control flow -->
@for (order of orders; track order.id) { ... }
@if (isLoading) { <spinner /> } @else { <content /> }

<!-- ✗ Never bind untrusted HTML -->
<div [innerHTML]="userInput">  <!-- XSS risk -->
```

## Common antipatterns to catch in review
- Subscribing inside subscribe (nested)
- Missing `trackBy` on `*ngFor` with mutable lists
- Mutating `@Input()` directly instead of emitting `@Output()`
- `ChangeDetectionStrategy.Default` on leaf components
- Logic in template expressions beyond simple property access
- `document.getElementById` or DOM manipulation inside components
- Missing unsubscribe for non-async-pipe subscriptions

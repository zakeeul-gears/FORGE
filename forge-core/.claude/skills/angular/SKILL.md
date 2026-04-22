---
name: angular
description: >
  Angular-specific patterns and conventions. Auto-loaded when angular.json is
  present. Covers standalone components, signals, reactive forms, services,
  HTTP client, routing, lazy loading, NgRx/signals state management, and
  testing with Jest/Karma. Load when planning, implementing, or reviewing
  Angular code.
---

# Angular Skill

This skill governs all Angular-specific decisions in the FORGE workflow.
Angular version matters — check it before generating code (standalone
components and signals are available from v14/v16+).

## Check Angular version first

```!
node -e "const p=require('./package.json'); console.log(p.dependencies['@angular/core'] || p.devDependencies['@angular/core'])" 2>/dev/null || echo "unknown"
```

## Load additional resources when needed

- Component patterns → read `resources/components.md`
- Services & HTTP → read `resources/services.md`
- State management → read `resources/state.md`
- Routing & lazy loading → read `resources/routing.md`
- Testing → read `resources/testing.md`

## Core conventions (always active)

### File naming
| Type | File pattern | Example |
|---|---|---|
| Component | `feature.component.ts` | `order-list.component.ts` |
| Service | `feature.service.ts` | `order.service.ts` |
| Guard | `feature.guard.ts` | `auth.guard.ts` |
| Interceptor | `feature.interceptor.ts` | `auth.interceptor.ts` |
| Pipe | `feature.pipe.ts` | `currency-format.pipe.ts` |
| Model/Interface | `feature.model.ts` | `order.model.ts` |
| Enum | `feature.enum.ts` | `order-status.enum.ts` |
| Store (NgRx) | `feature.store.ts` or `feature.actions.ts` etc. | |

### Class naming
| Type | Convention | Example |
|---|---|---|
| Component | PascalCase + Component | `OrderListComponent` |
| Service | PascalCase + Service | `OrderService` |
| Guard | PascalCase + Guard | `AuthGuard` |
| Interface | PascalCase (no prefix) | `Order`, `OrderItem` |
| Enum | PascalCase | `OrderStatus` |

### Component rules
- Prefer **standalone components** (Angular 14+)
- Use `OnPush` change detection by default
- Keep templates under ~100 lines — extract sub-components if larger
- No business logic in components — delegate to services
- Use `async` pipe in templates for Observables; unsubscribe Subjects in `ngOnDestroy`
- Input/Output naming: `@Input() orderId: number`, `@Output() orderCreated = new EventEmitter<Order>()`

### Service rules
- Injectable at `root` level by default (`providedIn: 'root'`)
- Return `Observable<T>` from all HTTP methods — never subscribe inside services
- Handle errors in services with `catchError`
- Use `HttpClient` — never raw `fetch`

### Models — always use TypeScript interfaces
```typescript
export interface Order {
  id: number;
  userId: number;
  status: OrderStatus;
  totalCents: number;
  confirmedAt: string | null;
  items?: OrderItem[];
}

export enum OrderStatus {
  Pending   = 'pending',
  Confirmed = 'confirmed',
  Shipped   = 'shipped',
}
```

### API responses — map to camelCase
Backend uses snake_case. Map in services, not templates:
```typescript
getOrders(): Observable<Order[]> {
  return this.http.get<ApiOrder[]>('/api/orders').pipe(
    map(orders => orders.map(this.mapOrder))
  );
}

private mapOrder(raw: ApiOrder): Order {
  return { id: raw.id, userId: raw.user_id, totalCents: raw.total_cents, ...};
}
```

### Environment config
Use Angular environment files — never hardcode URLs:
```typescript
// environment.ts
export const environment = { apiUrl: 'http://localhost:8000/api', production: false };
```

### Security checklist (FORGE review will check)
- [ ] No `innerHTML` binding with user data (XSS)
- [ ] Auth token sent via interceptor, not per-request
- [ ] Route guards on protected routes
- [ ] Sensitive data not stored in `localStorage` (use memory or `sessionStorage`)
- [ ] API URLs from environment config, not hardcoded
- [ ] No `eval()` or `Function()` calls

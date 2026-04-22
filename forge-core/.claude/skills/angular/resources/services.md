# Angular Services & HTTP Patterns

## HTTP service pattern

```typescript
// order.service.ts
@Injectable({ providedIn: 'root' })
export class OrderService {
  private readonly baseUrl = `${environment.apiUrl}/orders`;

  constructor(private http: HttpClient) {}

  getAll(): Observable<Order[]> {
    return this.http.get<ApiOrder[]>(this.baseUrl).pipe(
      map(orders => orders.map(mapOrder)),
      catchError(this.handleError)
    );
  }

  getById(id: number): Observable<Order> {
    return this.http.get<ApiOrder>(`${this.baseUrl}/${id}`).pipe(
      map(mapOrder),
      catchError(this.handleError)
    );
  }

  create(payload: CreateOrderPayload): Observable<Order> {
    return this.http.post<ApiOrder>(this.baseUrl, payload).pipe(
      map(mapOrder),
      catchError(this.handleError)
    );
  }

  cancel(id: number): Observable<void> {
    return this.http.delete<void>(`${this.baseUrl}/${id}`).pipe(
      catchError(this.handleError)
    );
  }

  private handleError(err: HttpErrorResponse): Observable<never> {
    const message = err.error?.message ?? 'An unexpected error occurred';
    return throwError(() => new Error(message));
  }
}

// Mapper — keep it co-located with the service
function mapOrder(raw: ApiOrder): Order {
  return {
    id:          raw.id,
    userId:      raw.user_id,
    status:      raw.status as OrderStatus,
    totalCents:  raw.total_cents,
    confirmedAt: raw.confirmed_at ?? null,
  };
}
```

## Auth interceptor

```typescript
// auth.interceptor.ts
export const authInterceptor: HttpInterceptorFn = (req, next) => {
  const token = inject(AuthService).token();
  if (!token) return next(req);

  return next(req.clone({
    setHeaders: { Authorization: `Bearer ${token}` }
  })).pipe(
    catchError(err => {
      if (err.status === 401) inject(AuthService).logout();
      return throwError(() => err);
    })
  );
};
```

Register in `app.config.ts`:
```typescript
provideHttpClient(withInterceptors([authInterceptor]))
```

## Loading state pattern

```typescript
@Injectable({ providedIn: 'root' })
export class OrderStore {
  private _orders   = signal<Order[]>([]);
  private _loading  = signal(false);
  private _error    = signal<string | null>(null);

  orders  = this._orders.asReadonly();
  loading = this._loading.asReadonly();
  error   = this._error.asReadonly();

  constructor(private service: OrderService) {}

  load(): void {
    this._loading.set(true);
    this._error.set(null);
    this.service.getAll().subscribe({
      next:     orders => { this._orders.set(orders); this._loading.set(false); },
      error:    err    => { this._error.set(err.message); this._loading.set(false); },
    });
  }
}
```

## Testing services

```typescript
describe('OrderService', () => {
  let service: OrderService;
  let httpMock: HttpTestingController;

  beforeEach(() => {
    TestBed.configureTestingModule({
      providers: [provideHttpClientTesting()]
    });
    service   = TestBed.inject(OrderService);
    httpMock  = TestBed.inject(HttpTestingController);
  });

  afterEach(() => httpMock.verify());

  it('maps snake_case to camelCase', () => {
    service.getById(1).subscribe(order => {
      expect(order.userId).toBe(42);
      expect(order.totalCents).toBe(1500);
    });

    const req = httpMock.expectOne('/api/orders/1');
    req.flush({ id: 1, user_id: 42, total_cents: 1500, status: 'pending', confirmed_at: null });
  });
});
```

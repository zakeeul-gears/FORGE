# CodeIgniter 3 Patterns

## Directory structure
```
application/
├── config/           ← config.php, database.php, routes.php, autoload.php
├── controllers/      ← extend CI_Controller
├── models/           ← extend CI_Model
├── views/            ← .php view files
├── libraries/        ← custom classes
├── helpers/          ← function files
└── hooks/            ← pre/post controller hooks
```

## Controller (CI3)
```php
class Order extends CI_Controller
{
    public function __construct()
    {
        parent::__construct();
        $this->load->model('Order_model');
        $this->load->library('form_validation');
        $this->load->helper('url');
    }

    public function create()
    {
        $this->form_validation->set_rules('status', 'Status', 'required|in_list[pending,confirmed]');

        if ($this->form_validation->run() === false) {
            $this->output->set_status_header(422)
                         ->set_content_type('application/json')
                         ->set_output(json_encode(['errors' => $this->form_validation->error_array()]));
            return;
        }

        $id = $this->Order_model->create($this->input->post(null, true));
        $this->output->set_status_header(201)
                     ->set_content_type('application/json')
                     ->set_output(json_encode(['id' => $id]));
    }
}
```

## Model (CI3)
```php
class Order_model extends CI_Model
{
    protected $table = 'orders';
    protected $allowed_fields = ['user_id', 'status', 'total_cents'];

    public function create(array $data): int
    {
        // Whitelist fields manually in CI3
        $safe = array_intersect_key($data, array_flip($this->allowed_fields));
        $this->db->insert($this->table, $safe);
        return $this->db->insert_id();
    }

    public function get_by_user(int $userId): array
    {
        return $this->db
            ->where('user_id', $userId)
            ->where('deleted_at', null)
            ->get($this->table)
            ->result_array();
    }
}
```

## Query Builder (CI3) — always use, never raw strings with user data
```php
// ✓ Safe — query builder escapes automatically
$this->db->where('id', $id)->get('orders');

// ✓ Safe — binding
$this->db->query('SELECT * FROM orders WHERE id = ?', [$id]);

// ✗ UNSAFE — never do this
$this->db->query("SELECT * FROM orders WHERE id = $id");
```

## Autoloading helpers and libraries
Configure `application/config/autoload.php`:
```php
$autoload['helper']    = ['url', 'form', 'html'];
$autoload['libraries'] = ['database', 'session'];
```

## CI3 antipatterns to catch in review
- `$this->input->post('field')` without the second `true` param (XSS filter off)
- Raw `$_POST`/`$_GET` use
- Direct string concat in queries: `"WHERE id = " . $id`
- No field whitelisting in models (all POST fields inserted)
- `result()` instead of `result_array()` then accessing as array
- `echo $data['user_input']` without `htmlspecialchars()`
- Logic in views

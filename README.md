# Rails engineer test

This application implements the Beequip Rails engineer coding exercise. It provides:

- A public, progressively-enhanced company search page backed by SQL queries.
- An admin-only (but unauthenticated) interface to import companies from a CSV file.
- Background processing to keep the UI responsive while long-running imports complete.

The instructions below cover everything needed to install, run, test, and operate the application locally.

## Prerequisites

- Ruby 3.1.x (developed and tested with Ruby 3.1.0)
- Bundler 2.3.x or newer
- Node.js 16+ (for Yarn) and Yarn 1.22.x
- SQLite 3

If you are using a Ruby version manager (e.g., `asdf`, `rbenv`, `rvm`), install Ruby 3.1.0 before continuing.

## Setup

Clone the repository and install all dependencies:

```
bundle install
yarn install
```

Set up the database (creates tables and loads schema):

```
bin/rails db:setup
```

> `db:setup` runs `db:create`, `db:schema:load`, and seeds if present. You can also run `bin/rails db:migrate` if the database already exists.

## Running the application

Start the Rails server:

```
bin/rails server
```

Then open http://localhost:3000/ in your browser.

### Public company search

- Navigate to http://localhost:3000/.
- Begin typing in the search field; results stream in as you type.
- Queries match company name, city, or CoC number and run on the database (no in-memory filtering).

### Admin CSV import

- Navigate to http://localhost:3000/admin/companies/new.
- Choose the CSV file you wish to import. A sample file is provided at `config/data/companies.csv`.
- Submit the form. Imports run in the background; the page updates live via Turbo Streams with progress and results.
- The import summary lists counts for imported/skipped rows and surfaces up to 25 validation errors.

Behind the scenes, imports are executed by `CompanyImportJob`, which enqueues asynchronously using Active Job's `:async` adapter in development/test. For production deployments, configure your preferred queue adapter (e.g., Sidekiq, DelayedJob).

## Running the test suite

Execute the test suite (model, service, and job tests):

```
bin/rails test
```

This command uses the test queue adapter to run background jobs inline, ensuring deterministic results.

## CSV format

Imports expect a semicolon-delimited CSV with headers:

- `coc_number` (required, unique; later rows overwrite earlier ones)
- `company_name` (required)
- `city` (required)

Rows missing a CoC number are skipped and recorded as errors in the import summary.

## Troubleshooting

- **Missing native dependencies**: Ensure SQLite development headers are installed (`libsqlite3-dev` on Debian/Ubuntu).
- **Background job adapter warnings**: For production-like environments, switch `config.active_job.queue_adapter` to a persistent adapter.
- **Stimulus/Turbo hot reloading**: The app uses Importmap; make sure the Rails development server is running so assets are served.

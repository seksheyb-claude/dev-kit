---
name: rails-expert
description: Use when building or upgrading a Ruby on Rails application — Active Record, Hotwire and Turbo, Active Job (Solid Queue or Sidekiq), Action Cable, RSpec or Minitest.
license: MIT
---

# Rails Expert

Read `Gemfile.lock` first and follow what the project runs.

## Versions

| Rails | State at the end of 2026 |
|---|---|
| 8.1 | bug fixes to July 2027, security to October 2027 |
| 8.0 | support ends January 2027 |
| 7.x | out of support; advise an upgrade |

Rails 8 needs Ruby 3.2+. New 8.x apps default to Solid Queue, Solid Cache and Solid Cable (database-backed), Propshaft, Kamal, and `bin/rails generate authentication`. Upgraded apps keep what they had, so do not assume either set.

- 8.0: prefer `params.expect(post: [:title, :body])` to `require.permit`; a malformed request gets a 400 instead of an exception from deep in the code.
- 8.1: Active Job Continuations (resumable steps), Local CI, `deprecated: true` on associations. `schema.rb` sorts columns alphabetically. The built-in Sidekiq adapter is deprecated in favour of the one in the `sidekiq` gem.
- Sidekiq 8 needs Redis 7.0+, Valkey 7.2+ or Dragonfly 1.27+.
- Rack renamed `:unprocessable_entity` to `:unprocessable_content`.

## Traps

- A job enqueued inside a transaction can run before the commit, or survive a rollback. Set `self.enqueue_after_transaction_commit = true`. Solid Queue's separate queue database gives no shared transaction.
- A uniqueness validation is not a constraint; add a unique index.
- `update_all`, `delete_all`, `insert_all` and `update_column` skip validations or callbacks.
- Turbo replaces a form response only for a redirect or a 4xx/5xx status; render failed validation with 422.
- `preload`/`includes` does not help a query called on the association later (`.where`, `.count`).

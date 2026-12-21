# Coding style

The rest is ponytail and `../preferences.md`. These are the fixed limits:

- Function: 50 lines. File: 200-400 typical, 800 ceiling (tests, generated and
  vendored files excepted; anything else over it states why).
- Nesting: 4 levels; early returns before that.
- Organize by feature, not by type.
- Same subject, one folder. Two files that share a prefix become a folder named
  for the subject, with short names inside that do not repeat it. A lone file
  stays flat. The folder's main piece may carry its name (`diff/diff.py`):

  ```text
  diff.py, diff_parse.py, diff_review.py   ->  diff/diff.py, parse.py, review.py
  user_model.py, user_service.py           ->  users/models.py, service.py
  test_diff_parse.py, test_diff_review.py  ->  tests/diff/test_parse.py, test_review.py
  backup_db.sh, backup_files.sh            ->  backup/db.sh, files.sh
  InvoiceForm.tsx, InvoiceList.tsx         ->  invoice/Form.tsx, List.tsx
  ```

  Apply it to new files, and to old ones when you are already working in that
  area; do not rename a project only for this.
- No abstraction before the second caller. A deliberate boundary (storage behind
  an interface) is not one.
- Validate at system boundaries; never trust external data.
- Never swallow an error silently.
- Magic number → named constant.

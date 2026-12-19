# Patterns

- **Skeleton first**: for new functionality, look for a proven skeleton project
  and build inside its structure before writing from nothing.
- **Repository**: data access behind one interface (find all, find by id, create,
  update, delete). Business logic depends on the interface, not on the storage:
  sources swap, tests mock.
- **API response envelope**: status indicator, data (null on error), error message
  (null on success), metadata for pages (total, page, limit).

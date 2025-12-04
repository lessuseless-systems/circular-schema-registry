# Category 3: Domain Methods

## Argument Matrix

| Method | blockchain | domain | Description |
|--------|-----------|--------|-------------|
| `getDomain` | ✓ | ✓ | Resolve a domain name to an address |

**Additional Test Variables**:
- `VALID_DOMAIN` = `test.cir` (Need to confirm a valid domain)
- `INVALID_DOMAIN` = `invalid_domain_format`
- `NONEXIST_DOMAIN` = `nonexistent.cir`

---

## Test Case Matrix

### `getDomain(blockchain, domain)`

| Test# | blockchain | domain | Expected Code | Expected Response | Actual Code | Actual Response |
|-------|-----------|--------|---------------|-------------------|-------------|-----------------|
| 9.1 | `VALID_BLOCKCHAIN` | `VALID_DOMAIN` | 200 | Returns resolved address |
| 9.2 | `EMPTY` | `VALID_DOMAIN` | 111 | Missing blockchain |
| 9.3 | `VALID_BLOCKCHAIN` | `EMPTY` | 118 | Missing Domain |
| 9.4 | `VALID_BLOCKCHAIN` | `NONEXIST_DOMAIN` | 404 | Domain not found |
| 9.5 | `VALID_BLOCKCHAIN` | `INVALID_DOMAIN` | 118 | Wrong format |
| 9.6 | `WITH_0X_BLOCKCHAIN` | `VALID_DOMAIN` | 200 | With 0x prefix |
| 9.7 | `VALID_BLOCKCHAIN` | `UPPERCASE_DOMAIN` | 200 | Case insensitive |
| 9.8 | `VALID_BLOCKCHAIN` | `SUBDOMAIN` | 200 | Subdomain resolution |
| 9.9 | `VALID_BLOCKCHAIN` | `DOMAIN_WITH_SPECIAL_CHARS` | 118 | Invalid characters |

---

## Summary for Category 3: Domain Methods

**Total Test Cases**: 6
- `getDomain`: 6 tests

**Coverage**:
- ✅ Valid domain resolution
- ✅ Missing parameters
- ✅ Non-existent domains
- ✅ Invalid domain format

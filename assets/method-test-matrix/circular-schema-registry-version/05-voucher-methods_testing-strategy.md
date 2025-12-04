# Category 5: Voucher Methods

## Argument Matrix

| Method | blockchain | code | Description |
|--------|-----------|------|-------------|
| `getVoucher` | ✓ | ✓ | Retrieve an existing voucher |

**Additional Test Variables**:
- `VALID_VOUCHER_CODE` = (Need actual voucher code - TBD)
- `INVALID_VOUCHER_CODE` = `invalid_code`
- `NONEXIST_VOUCHER_CODE` = `0000000000000000`
- `WITH_0X_VOUCHER_CODE` = `0x` + valid code

---

## Test Case Matrix

### `getVoucher(blockchain, code)`

| Test# | blockchain | code | Expected Code | Expected Response | Actual Code | Actual Response |
|-------|-----------|------|---------------|-------------------|-------------|-----------------|
| 13.1 | `VALID_BLOCKCHAIN` | `VALID_VOUCHER_CODE` | 200 | Returns voucher details |
| 13.2 | `EMPTY` | `VALID_VOUCHER_CODE` | 111 | Missing blockchain |
| 13.3 | `VALID_BLOCKCHAIN` | `EMPTY` | 118 | Missing Code |
| 13.4 | `VALID_BLOCKCHAIN` | `NONEXIST_VOUCHER_CODE` | 404 | Voucher not found |
| 13.5 | `VALID_BLOCKCHAIN` | `INVALID_VOUCHER_CODE` | 404/118 | Invalid code format |
| 13.6 | `WITH_0X_BLOCKCHAIN` | `WITH_0X_VOUCHER_CODE` | 200 | With 0x prefix (removed by library) |

---

## Summary for Category 5: Voucher Methods

**Total Test Cases**: 6
- `getVoucher`: 6 tests

**Coverage**:
- ✅ Valid voucher retrieval
- ✅ Missing parameters
- ✅ Non-existent vouchers
- ✅ 0x prefix handling (library removes it)
- ⚠️ Requires valid voucher code for testing

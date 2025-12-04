# Category 6: Block Methods

## Argument Matrix

| Method | blockchain | num/start | end | Description |
|--------|-----------|-----------|-----|-------------|
| `getBlock` | ✓ | ✓ | - | Retrieve a specific block |
| `getBlockRange` | ✓ | ✓ | ✓ | Retrieve a range of blocks |
| `getBlockCount` | ✓ | - | - | Get current block height |

**Additional Test Variables**:
- `VALID_BLOCK_NUM` = `1` (Genesis block or early block)
- `INVALID_BLOCK_NUM` = `-1`
- `FUTURE_BLOCK_NUM` = `999999999`
- `RANGE_START` = `1`
- `RANGE_END` = `10`

---

## Test Case Matrix

### `getBlock(blockchain, num)`

| Test# | blockchain | num | Expected Code | Expected Response | Actual Code | Actual Response |
|-------|-----------|-----|---------------|-------------------|-------------|-----------------|
| 14.1 | `VALID_BLOCKCHAIN` | `VALID_BLOCK_NUM` | 200 | Returns block details |
| 14.2 | `EMPTY` | `VALID_BLOCK_NUM` | 111 | Missing blockchain |
| 14.3 | `VALID_BLOCKCHAIN` | `EMPTY` | 118 | Missing Block Number |
| 14.4 | `VALID_BLOCKCHAIN` | `FUTURE_BLOCK_NUM` | 404 | Block not found |
| 14.5 | `VALID_BLOCKCHAIN` | `INVALID_BLOCK_NUM` | 118 | Invalid format |
| 14.6 | `WITH_0X_BLOCKCHAIN` | `VALID_BLOCK_NUM` | 200 | With 0x prefix |

---

### `getBlockRange(blockchain, start, end)`

| Test# | blockchain | start | end | Expected Code | Expected Response | Actual Code | Actual Response |
|-------|-----------|-------|-----|---------------|-------------------|-------------|-----------------|
| 15.1 | `VALID_BLOCKCHAIN` | `RANGE_START` | `RANGE_END` | 200 | Returns array of blocks |
| 15.2 | `VALID_BLOCKCHAIN` | `10` | `0` | 200 | Last 10 blocks (special case) |
| 15.3 | `EMPTY` | `RANGE_START` | `RANGE_END` | 111 | Missing blockchain |
| 15.4 | `VALID_BLOCKCHAIN` | `EMPTY` | `RANGE_END` | 118 | Missing Start |
| 15.5 | `VALID_BLOCKCHAIN` | `RANGE_START` | `EMPTY` | 118 | Missing End |
| 15.6 | `WITH_0X_BLOCKCHAIN` | `RANGE_START` | `RANGE_END` | 200 | With 0x prefix |
| 15.7 | `VALID_BLOCKCHAIN` | `10` | `5` | 400/200 | Start > End (Invalid range) |
| 15.8 | `VALID_BLOCKCHAIN` | `1` | `1000000` | 400/200 | Range too large |

---

### `getBlockCount(blockchain)`

| Test# | blockchain | Expected Code | Expected Response | Actual Code | Actual Response |
|-------|-----------|---------------|-------------------|-------------|-----------------|
| 16.1 | `VALID_BLOCKCHAIN` | 200 | Returns current height |
| 16.2 | `EMPTY` | 111 | Missing blockchain |
| 16.3 | `INVALID_BLOCKCHAIN` | 111 | Invalid blockchain |
| 16.4 | `WITH_0X_BLOCKCHAIN` | 200 | With 0x prefix |

---

## Summary for Category 6: Block Methods

**Total Test Cases**: 16
- `getBlock`: 6 tests
- `getBlockRange`: 6 tests
- `getBlockCount`: 4 tests

**Coverage**:
- ✅ Valid block retrieval
- ✅ Block ranges (forward and backward)
- ✅ Current height check
- ✅ Missing parameters
- ✅ Non-existent blocks
- ✅ 0x prefix handling

# Category 4: Asset Methods

## Argument Matrix

| Method | blockchain | name | Description |
|--------|-----------|------|-------------|
| `getAssetList` | ✓ | - | Get list of all assets on blockchain |
| `getAsset` | ✓ | ✓ | Get specific asset descriptor |
| `getAssetSupply` | ✓ | ✓ | Get total, circulating, and residual supply |

**Additional Test Variables**:
- `VALID_ASSET` = `CIRX`
- `INVALID_ASSET` = `INVALID_ASSET_NAME`
- `LOWERCASE_ASSET` = `cirx`

---

## Test Case Matrix

### `getAssetList(blockchain)`

| Test# | blockchain | Expected Code | Expected Response | Actual Code | Actual Response |
|-------|-----------|---------------|-------------------|-------------|-----------------|
| 10.1 | `VALID_BLOCKCHAIN` | 200 | Returns list including CIRX |
| 10.2 | `EMPTY` | 111 | Missing blockchain |
| 10.3 | `INVALID_BLOCKCHAIN` | 111 | Invalid blockchain |
| 10.4 | `WITH_0X_BLOCKCHAIN` | 200 | With 0x prefix |

---

### `getAsset(blockchain, name)`

| Test# | blockchain | name | Expected Code | Expected Response | Actual Code | Actual Response |
|-------|-----------|------|---------------|-------------------|-------------|-----------------|
| 11.1 | `VALID_BLOCKCHAIN` | `VALID_ASSET` | 200 | Returns CIRX descriptor |
| 11.2 | `EMPTY` | `VALID_ASSET` | 111 | Missing blockchain |
| 11.3 | `VALID_BLOCKCHAIN` | `EMPTY` | 118 | Missing Asset Name |
| 11.4 | `VALID_BLOCKCHAIN` | `INVALID_ASSET` | 404 | Asset not found |
| 11.5 | `VALID_BLOCKCHAIN` | `LOWERCASE_ASSET` | 200 | Case insensitive check |
| 11.6 | `WITH_0X_BLOCKCHAIN` | `VALID_ASSET` | 200 | With 0x prefix |
| 11.7 | `VALID_BLOCKCHAIN` | `LONG_ASSET_NAME` | 404/118 | Asset name too long |
| 11.8 | `VALID_BLOCKCHAIN` | `ASSET_WITH_SPECIAL_CHARS` | 118 | Invalid characters |

---

### `getAssetSupply(blockchain, name)`

| Test# | blockchain | name | Expected Code | Expected Response | Actual Code | Actual Response |
|-------|-----------|------|---------------|-------------------|-------------|-----------------|
| 12.1 | `VALID_BLOCKCHAIN` | `VALID_ASSET` | 200 | Returns supply details |
| 12.2 | `EMPTY` | `VALID_ASSET` | 111 | Missing blockchain |
| 12.3 | `VALID_BLOCKCHAIN` | `EMPTY` | 118 | Missing Asset Name |
| 12.4 | `VALID_BLOCKCHAIN` | `INVALID_ASSET` | 404 | Asset not found |
| 12.5 | `VALID_BLOCKCHAIN` | `LOWERCASE_ASSET` | 200 | Case insensitive check |
| 12.6 | `WITH_0X_BLOCKCHAIN` | `VALID_ASSET` | 200 | With 0x prefix |

---

## Summary for Category 4: Asset Methods

**Total Test Cases**: 16
- `getAssetList`: 4 tests
- `getAsset`: 6 tests
- `getAssetSupply`: 6 tests

**Coverage**:
- ✅ Valid asset retrieval
- ✅ Missing parameters
- ✅ Non-existent assets
- ✅ Case sensitivity
- ✅ 0x prefix handling

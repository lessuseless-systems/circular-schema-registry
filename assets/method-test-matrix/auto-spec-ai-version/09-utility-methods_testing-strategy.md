# Category 9: Utility Methods

## Argument Matrix

| Method | arg1 | arg2 | arg3 | Description |
|--------|------|------|------|-------------|
| `setNAGKey` | key | - | - | Set the API key |
| `setNAGURL` | url | - | - | Set the API URL |
| `getNAGURL` | - | - | - | Get current API URL |
| `getNAGKey` | - | - | - | Get current API Key |
| `hexFix` | string | - | - | Remove '0x' prefix |
| `stringToHex` | string | - | - | Convert string to hex |
| `hexToString` | hex | - | - | Convert hex to string |
| `signMessage` | message | privateKey | - | Sign a message |
| `verifySignature` | publicKey | message | signature | Verify a signature |
| `getPublicKey` | privateKey | - | - | Derive public key |
| `getFormattedTimestamp` | - | - | - | Get current timestamp |

**Additional Test Variables**:
- `TEST_MESSAGE` = `Hello Circular`
- `TEST_HEX` = `48656c6c6f2043697263756c6172` (Hex for "Hello Circular")
- `TEST_URL` = `https://test.nag.url`
- `TEST_KEY` = `test_api_key`

---

## Test Case Matrix

### Configuration Methods

| Test# | Method | Args | Expected Result | Actual Code | Actual Result |
|-------|--------|------|-----------------|-------------|---------------|
| 25.1 | `setNAGURL` | `TEST_URL` | `getNAGURL()` returns `TEST_URL` |
| 25.2 | `setNAGKey` | `TEST_KEY` | `getNAGKey()` returns `TEST_KEY` |
| 25.3 | `getNAGURL` | - | Returns default or set URL |
| 25.4 | `getNAGKey` | - | Returns default or set Key |

### Hex Utilities

| Test# | Method | Args | Expected Result | Actual Code | Actual Result |
|-------|--------|------|-----------------|-------------|---------------|
| 26.1 | `hexFix` | `0x123` | `123` |
| 26.2 | `hexFix` | `123` | `123` |
| 26.3 | `stringToHex` | `TEST_MESSAGE` | `TEST_HEX` |
| 26.4 | `hexToString` | `TEST_HEX` | `TEST_MESSAGE` |
| 26.5 | `hexToString` | `0x` + `TEST_HEX` | `TEST_MESSAGE` |
| 26.6 | `hexFix` | `NON_STRING_INPUT` | `""` (Empty string) |
| 26.7 | `hexToString` | `INVALID_HEX_STRING` | Empty or partial string |

### Cryptographic Utilities

| Test# | Method | Args | Expected Result | Actual Code | Actual Result |
|-------|--------|------|-----------------|-------------|---------------|
| 27.1 | `getPublicKey` | `PRIVATE_KEY` | Returns valid public key |
| 27.2 | `signMessage` | `TEST_MESSAGE`, `PRIVATE_KEY` | Returns valid signature |
| 27.3 | `verifySignature` | `PUB_KEY`, `TEST_MESSAGE`, `SIG` | Returns `true` |
| 27.4 | `verifySignature` | `PUB_KEY`, `TEST_MESSAGE`, `BAD_SIG` | Returns `false` |
| 27.5 | `getPublicKey` | `INVALID_PRIVATE_KEY` | Error / Exception |
| 27.6 | `verifySignature` | `INVALID_PUB_KEY`, `TEST_MESSAGE`, `SIG` | Error / False |

### Other Utilities

| Test# | Method | Args | Expected Result | Actual Code | Actual Result |
|-------|--------|------|-----------------|-------------|---------------|
| 28.1 | `getFormattedTimestamp` | - | Returns `YYYY:MM:DD-hh:mm:ss` |

---

## Summary for Category 9: Utility Methods

**Total Test Cases**: 14
- Configuration: 4 tests
- Hex Utils: 5 tests
- Crypto Utils: 4 tests
- Timestamp: 1 test

**Coverage**:
- ✅ Configuration getters/setters
- ✅ Hex conversion and fixing
- ✅ Key derivation and signing
- ✅ Signature verification
- ✅ Timestamp formatting

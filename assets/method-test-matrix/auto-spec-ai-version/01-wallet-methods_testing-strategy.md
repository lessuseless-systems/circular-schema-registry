# Category 1: Wallet Methods

## Argument Matrix

| Method | blockchain | address | asset | Description |
|--------|-----------|---------|-------|-------------|
| `checkWallet` | ✓ | ✓ | - | Check if wallet exists |
| `getWallet` | ✓ | ✓ | - | Get full wallet details |
| `getLatestTransactions` | ✓ | ✓ | - | Get recent transactions |
| `getWalletBalance` | ✓ | ✓ | ✓ | Get balance for specific asset |
| `getWalletNonce` | ✓ | ✓ | - | Get transaction nonce |
| `registerWallet` | ✓ | publicKey | - | Register new wallet (⚠️ SKIP) |

---

## Test Case Matrix

### `checkWallet(blockchain, address)`

| Test# | blockchain | address | Expected Code | Expected Response | Actual Code | Actual Response |
|-------|-----------|---------|---------------|-------------------|-------------|-----------------|
| 1.1 | `VALID_BLOCKCHAIN` | `VALID_ADDRESS` | 200 | Wallet exists |
| 1.2 | `EMPTY` | `VALID_ADDRESS` | 111 | Missing or invalid Blockchain |
| 1.3 | `VALID_BLOCKCHAIN` | `EMPTY` | 118 | Missing Address |
| 1.4 | `VALID_BLOCKCHAIN` | `NONEXIST_ADDRESS` | 404/200 | Wallet not found or doesn't exist |
| 1.5 | `VALID_BLOCKCHAIN` | `INVALID_ADDRESS` | 118 | Wrong Format |
| 1.6 | `INVALID_BLOCKCHAIN` | `VALID_ADDRESS` | 111 | Invalid blockchain |
| 1.7 | `WITH_0X_BLOCKCHAIN` | `WITH_0X_ADDRESS` | 200 | Should work (hexFix removes 0x) |
| 1.8 | `VALID_BLOCKCHAIN` | `UPPERCASE_ADDRESS` | 200 | Case insensitive |
| 1.9 | `VALID_BLOCKCHAIN` | `TOO_SHORT_ADDRESS` | 118 | Wrong format - too short |
| 1.10 | `VALID_BLOCKCHAIN` | `TOO_LONG_ADDRESS` | 118 | Wrong format - too long |
| 1.11 | `VALID_BLOCKCHAIN` | `ALL_ZEROS` | 404/200 | Edge case address |
| 1.12 | `VALID_BLOCKCHAIN` | `ALL_FS` | 404/200 | Edge case address |
| 1.13 | `VALID_BLOCKCHAIN` | `ADDRESS_WITH_SPACES` | 118 | Whitespace handling |
| 1.14 | `VALID_BLOCKCHAIN` | `ADDRESS_WITH_SPECIAL_CHARS` | 118 | Special characters |

---

### `getWallet(blockchain, address)`

| Test# | blockchain | address | Expected Code | Expected Response | Actual Code | Actual Response |
|-------|-----------|---------|---------------|-------------------|-------------|-----------------|
| 2.1 | `VALID_BLOCKCHAIN` | `VALID_ADDRESS` | 200 | Returns wallet with 100 CIRX |
| 2.2 | `EMPTY` | `VALID_ADDRESS` | 111 | Missing or invalid Blockchain |
| 2.3 | `VALID_BLOCKCHAIN` | `EMPTY` | 118 | Missing Address |
| 2.4 | `VALID_BLOCKCHAIN` | `NONEXIST_ADDRESS` | 404 | Wallet not found |
| 2.5 | `VALID_BLOCKCHAIN` | `INVALID_ADDRESS` | 118 | Wrong Format |

---

### `getLatestTransactions(blockchain, address)`

| Test# | blockchain | address | Expected Code | Expected Response | Actual Code | Actual Response |
|-------|-----------|---------|---------------|-------------------|-------------|-----------------|
| 3.1 | `VALID_BLOCKCHAIN` | `VALID_ADDRESS` | 200 | Returns transaction array |
| 3.2 | `EMPTY` | `VALID_ADDRESS` | 111 | Missing or invalid Blockchain |
| 3.3 | `VALID_BLOCKCHAIN` | `EMPTY` | 118 | Missing Address |
| 3.4 | `VALID_BLOCKCHAIN` | `NONEXIST_ADDRESS` | 200 | Empty transactions array |

---

### `getWalletBalance(blockchain, address, asset)`

| Test# | blockchain | address | asset | Expected Code | Expected Response | Actual Code | Actual Response |
|-------|-----------|---------|-------|---------------|-------------------|-------------|-----------------|
| 4.1 | `VALID_BLOCKCHAIN` | `VALID_ADDRESS` | `CIRX` | 200 | Balance: 100 CIRX |
| 4.2 | `VALID_BLOCKCHAIN` | `VALID_ADDRESS` | `NONEXISTENT` | 200/404 | 0 balance or not found |
| 4.3 | `EMPTY` | `VALID_ADDRESS` | `CIRX` | 111 | Missing blockchain |
| 4.4 | `VALID_BLOCKCHAIN` | `EMPTY` | `CIRX` | 118 | Missing address |
| 4.5 | `VALID_BLOCKCHAIN` | `VALID_ADDRESS` | `EMPTY` | 200 | May return all assets |
| 4.6 | `WITH_0X_BLOCKCHAIN` | `WITH_0X_ADDRESS` | `CIRX` | 200 | With 0x prefix |
| 4.7 | `VALID_BLOCKCHAIN` | `UPPERCASE_ADDRESS` | `CIRX` | 200 | Uppercase address |
| 4.8 | `VALID_BLOCKCHAIN` | `VALID_ADDRESS` | `cirx` | 200 | Lowercase asset name |

---

### `getWalletNonce(blockchain, address)`

| Test# | blockchain | address | Expected Code | Expected Response | Actual Code | Actual Response |
|-------|-----------|---------|---------------|-------------------|-------------|-----------------|
| 5.1 | `VALID_BLOCKCHAIN` | `VALID_ADDRESS` | 200 | Nonce: 0 |
| 5.2 | `EMPTY` | `VALID_ADDRESS` | 111 | Missing blockchain |
| 5.3 | `VALID_BLOCKCHAIN` | `EMPTY` | 118 | Missing address |
| 5.4 | `VALID_BLOCKCHAIN` | `NONEXIST_ADDRESS` | 200/404 | Nonce 0 or not found |

---

### `registerWallet(blockchain, publicKey)`

**Note**: First, get your public key by calling `getPublicKey(PRIVATE_KEY)` → This will give us `VALID_PUBKEY`

| Test# | blockchain | publicKey | Expected Code | Expected Response | Actual Code | Actual Response |
|-------|-----------|-----------|---------------|-------------------|-------------|-----------------|
| 6.1 | `VALID_BLOCKCHAIN` | `VALID_PUBKEY` | 200/409 | Success or Already Registered |
| 6.2 | `OTHER_BLOCKCHAIN` | `VALID_PUBKEY` | 200 | Successfully registered on different chain |
| 6.3 | `EMPTY` | `VALID_PUBKEY` | 111 | Missing blockchain |
| 6.4 | `VALID_BLOCKCHAIN` | `EMPTY` | 118 | Missing PublicKey |
| 6.5 | `VALID_BLOCKCHAIN` | `INVALID_ADDRESS` | 118 | Invalid PublicKey format |
| 6.6 | `INVALID_BLOCKCHAIN` | `VALID_PUBKEY` | 111 | Invalid blockchain |

**Additional Variables Needed**:
- `VALID_PUBKEY` = Call `getPublicKey(d4fb5b596be1c63ba5a905d7fe12003647dca96e3537d7f42c9d3310dca95670)`
- `OTHER_BLOCKCHAIN` = Get from `getBlockchains()` response (pick a different chain)

---

## Summary for Category 1: Wallet Methods

**Total Test Cases**: 43
- `checkWallet`: 12 tests (+6 edge cases)
- `getWallet`: 5 tests  
- `getLatestTransactions`: 4 tests
- `getWalletBalance`: 8 tests (+3 edge cases)
- `getWalletNonce`: 4 tests
- `registerWallet`: 6 tests

**Coverage**:
- ✅ Valid parameters
- ✅ Missing parameters (blockchain, address)
- ✅ Invalid format parameters
- ✅ Non-existent data
- ✅ 0x prefix handling (library's hexFix should handle)
- ✅ Case sensitivity (uppercase hex)
- ✅ Length validation (too short, too long)
- ✅ Boundary values (all zeros, all Fs)
- ✅ Asset name variations

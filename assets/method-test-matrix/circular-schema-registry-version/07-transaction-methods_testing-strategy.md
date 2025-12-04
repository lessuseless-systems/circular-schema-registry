# Category 7: Transaction Methods

## Argument Matrix

| Method | blockchain | id/txID | address/from/to | start/date | end | nodeID | Description |
|--------|-----------|---------|-----------------|------------|-----|--------|-------------|
| `getPendingTransaction` | ✓ | ✓ | - | - | - | - | Search pending tx by ID |
| `getTransactionbyID` | ✓ | ✓ | - | ✓ (start) | ✓ | - | Search tx by ID (pending + chain) |
| `getTransactionbyNode` | ✓ | - | - | ✓ (start) | ✓ | ✓ | Search txs broadcasted by node |
| `getTransactionbyAddress` | ✓ | - | ✓ | ✓ (start) | ✓ | - | Search txs involving address |
| `getTransactionbyDate` | ✓ | - | ✓ | ✓ (startDate) | ✓ (endDate) | - | Search txs by date range |
| `sendTransaction` | ✓ | ✓ | ✓ (from, to) | ✓ (timestamp) | - | - | Submit a new transaction |
| `getTransactionOutcome` | ✓ | ✓ | - | - | - | - | Poll for tx confirmation |

**Additional Test Variables**:
- `VALID_TX_ID` = `64_char_hex_string` (Need a real one or mock)
- `VALID_NODE_ID` = `64_char_hex_string` (Need a real one)
- `VALID_START_BLOCK` = `0`
- `VALID_END_BLOCK` = `10`
- `VALID_START_DATE` = `2024-01-01`
- `VALID_END_DATE` = `2024-12-31`
- `VALID_TIMESTAMP` = `2024:01:01-12:00:00` (Format: YYYY:MM:DD-hh:mm:ss)
- `TX_TYPE` = `C_TYPE_TRANSFER`

---

## Test Case Matrix

### `getPendingTransaction(blockchain, txID)`

| Test# | blockchain | txID | Expected Code | Expected Response | Actual Code | Actual Response |
|-------|-----------|------|---------------|-------------------|-------------|-----------------|
| 17.1 | `VALID_BLOCKCHAIN` | `VALID_TX_ID` | 200 | Returns pending tx details |
| 17.2 | `EMPTY` | `VALID_TX_ID` | 111 | Missing blockchain |
| 17.3 | `VALID_BLOCKCHAIN` | `EMPTY` | 118 | Missing Transaction ID |
| 17.4 | `VALID_BLOCKCHAIN` | `NONEXIST_TX_ID` | 404 | Transaction not found |

---

### `getTransactionbyID(blockchain, txID, start, end)`

| Test# | blockchain | txID | start | end | Expected Code | Expected Response | Actual Code | Actual Response |
|-------|-----------|------|-------|-----|---------------|-------------------|-------------|-----------------|
| 18.1 | `VALID_BLOCKCHAIN` | `VALID_TX_ID` | `0` | `10` | 200 | Returns tx details |
| 18.2 | `VALID_BLOCKCHAIN` | `VALID_TX_ID` | `0` | `0` | 200 | Search from last block |
| 18.3 | `EMPTY` | `VALID_TX_ID` | `0` | `10` | 111 | Missing blockchain |
| 18.4 | `VALID_BLOCKCHAIN` | `EMPTY` | `0` | `10` | 118 | Missing Transaction ID |

---

### `getTransactionbyNode(blockchain, nodeID, start, end)`

| Test# | blockchain | nodeID | start | end | Expected Code | Expected Response | Actual Code | Actual Response |
|-------|-----------|--------|-------|-----|---------------|-------------------|-------------|-----------------|
| 19.1 | `VALID_BLOCKCHAIN` | `VALID_NODE_ID` | `0` | `10` | 200 | Returns tx list |
| 19.2 | `EMPTY` | `VALID_NODE_ID` | `0` | `10` | 111 | Missing blockchain |
| 19.3 | `VALID_BLOCKCHAIN` | `EMPTY` | `0` | `10` | 118 | Missing Node ID |

---

### `getTransactionbyAddress(blockchain, address, start, end)`

| Test# | blockchain | address | start | end | Expected Code | Expected Response | Actual Code | Actual Response |
|-------|-----------|---------|-------|-----|---------------|-------------------|-------------|-----------------|
| 20.1 | `VALID_BLOCKCHAIN` | `VALID_ADDRESS` | `0` | `10` | 200 | Returns tx list |
| 20.2 | `EMPTY` | `VALID_ADDRESS` | `0` | `10` | 111 | Missing blockchain |
| 20.3 | `VALID_BLOCKCHAIN` | `EMPTY` | `0` | `10` | 118 | Missing Address |

---

### `getTransactionbyDate(blockchain, address, startDate, endDate)`

| Test# | blockchain | address | startDate | endDate | Expected Code | Expected Response | Actual Code | Actual Response |
|-------|-----------|---------|-----------|---------|---------------|-------------------|-------------|-----------------|
| 21.1 | `VALID_BLOCKCHAIN` | `VALID_ADDRESS` | `VALID_START_DATE` | `VALID_END_DATE` | 200 | Returns tx list |
| 21.2 | `EMPTY` | `VALID_ADDRESS` | `VALID_START_DATE` | `VALID_END_DATE` | 111 | Missing blockchain |
| 21.3 | `VALID_BLOCKCHAIN` | `EMPTY` | `VALID_START_DATE` | `VALID_END_DATE` | 118 | Missing Address |
| 21.4 | `VALID_BLOCKCHAIN` | `VALID_ADDRESS` | `EMPTY` | `VALID_END_DATE` | 118 | Missing Start Date |
| 21.5 | `VALID_BLOCKCHAIN` | `VALID_ADDRESS` | `INVALID_DATE_FORMAT` | `VALID_END_DATE` | 118 | Invalid Date Format |
| 21.6 | `VALID_BLOCKCHAIN` | `VALID_ADDRESS` | `VALID_END_DATE` | `VALID_START_DATE` | 200/400 | Start Date > End Date |

---

### `sendTransaction(...)`

**Parameters**: `id`, `from`, `to`, `timestamp`, `type`, `payload`, `nonce`, `signature`, `blockchain`

| Test# | Description | Expected Code | Expected Response | Actual Code | Actual Response |
|-------|-------------|---------------|-------------------|-------------|-----------------|
| 22.1 | Valid Transfer | 200 | Transaction submitted |
| 22.2 | Missing Signature | 118 | Missing Signature |
| 22.3 | Invalid Signature | 401 | Signature verification failed |
| 22.4 | Replay (Same Nonce) | 409 | Duplicate transaction / Bad Nonce |
| 22.5 | Large Payload | 200/413 | Payload too large |
| 22.6 | Invalid Transaction Type | 400 | Unknown transaction type |

**⚠️ Note**: `sendTransaction` requires generating a valid signature using `signMessage` or an external tool.

---

### `getTransactionOutcome(blockchain, txID, timeoutSec, intervalSec)`

| Test# | blockchain | txID | timeout | interval | Expected Result |
|-------|-----------|------|---------|----------|-----------------|
| 23.1 | `VALID_BLOCKCHAIN` | `VALID_TX_ID` | `10` | `1` | Resolves with tx details |
| 23.2 | `VALID_BLOCKCHAIN` | `NONEXIST_TX_ID` | `5` | `1` | Rejects with Timeout |

---

## Summary for Category 7: Transaction Methods

**Total Test Cases**: 25+
- `getPendingTransaction`: 4 tests
- `getTransactionbyID`: 4 tests
- `getTransactionbyNode`: 3 tests
- `getTransactionbyAddress`: 3 tests
- `getTransactionbyDate`: 4 tests
- `sendTransaction`: 4 tests
- `getTransactionOutcome`: 2 tests

**Coverage**:
- ✅ Pending vs Confirmed transactions
- ✅ Search by ID, Node, Address, Date
- ✅ Transaction submission (basic)
- ✅ Polling/Outcome check
- ✅ Missing parameters

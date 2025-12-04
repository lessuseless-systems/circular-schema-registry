# Category 2: Smart Contract Methods

## Argument Matrix

| Method | blockchain | from | address | project | request | Description |
|--------|-----------|------|---------|---------|---------|-------------|
| `testContract` | ✓ | ✓ | - | ✓ | - | Test/validate contract code (dry run) |
| `callContract` | ✓ | ✓ | ✓ | - | ✓ | Call deployed contract method |

**Additional Test Variables**:
- `SIMPLE_CONTRACT` = `var CRC_Contract = { _Name: "Test", __HelloWorld: function() { println("Hello"); } };`
- `HELLO_WORLD_CONTRACT` = (Full Hello World contract)
- `INVALID_CONTRACT` = `not valid javascript`
- `DEPLOYED_CONTRACT_ADDR` = (Need actual deployed contract - TBD)
- `VOTING_CONTRACT_PROJECT` = Concatenation of `Definitions.hc`, `SHA256.hc`, `StrUtil.hc`, `Contract.hc`, `Test.hc` (from CRC-Voting.xml)

---

## Test Case Matrix

### `testContract(blockchain, from, project)`

**Purpose**: Validate smart contract code without deploying it

| Test# | blockchain | from | project | Expected Code | Expected Response | Actual Code | Actual Response |
|-------|-----------|------|---------|---------------|-------------------|-------------|-----------------|
| 7.1 | `VALID_BLOCKCHAIN` | `VALID_ADDRESS` | `SIMPLE_CONTRACT` | 200 | Contract validation success |
| 7.2 | `VALID_BLOCKCHAIN` | `VALID_ADDRESS` | `HELLO_WORLD_CONTRACT` | 200 | Full contract validation |
| 7.3 | `EMPTY` | `VALID_ADDRESS` | `SIMPLE_CONTRACT` | 111 | Missing blockchain |
| 7.4 | `VALID_BLOCKCHAIN` | `EMPTY` | `SIMPLE_CONTRACT` | 118 | Missing Address/From |
| 7.5 | `VALID_BLOCKCHAIN` | `VALID_ADDRESS` | `EMPTY` | 118 | Missing Project |
| 7.6 | `VALID_BLOCKCHAIN` | `VALID_ADDRESS` | `INVALID_CONTRACT` | 400/500 | Syntax error |
| 7.7 | `VALID_BLOCKCHAIN` | `NONEXIST_ADDRESS` | `SIMPLE_CONTRACT` | 200/404 | Non-existent sender |
| 7.8 | `INVALID_BLOCKCHAIN` | `VALID_ADDRESS` | `SIMPLE_CONTRACT` | 111 | Invalid blockchain |
| 7.9 | `WITH_0X_BLOCKCHAIN` | `WITH_0X_ADDRESS` | `SIMPLE_CONTRACT` | 200 | With 0x prefix |
| 7.10 | `VALID_BLOCKCHAIN` | `VALID_ADDRESS` | `VOTING_CONTRACT_PROJECT` | 200 | Should output "Vote Casted by..." |

---

### `callContract(blockchain, from, address, request)`

**Purpose**: Call a method on an already deployed smart contract

| Test# | blockchain | from | address | request | Expected Code | Expected Response | Actual Code | Actual Response |
|-------|-----------|------|---------|---------|---------------|-------------------|-------------|-----------------|
| 8.1 | `VALID_BLOCKCHAIN` | `VALID_ADDRESS` | `DEPLOYED_CONTRACT_ADDR` | `{"function": "__HelloWorld"}` | 200 | Method result |
| 8.2 | `EMPTY` | `VALID_ADDRESS` | `DEPLOYED_CONTRACT_ADDR` | `{"function": "__HelloWorld"}` | 111 | Missing blockchain |
| 8.3 | `VALID_BLOCKCHAIN` | `EMPTY` | `DEPLOYED_CONTRACT_ADDR` | `{"function": "__HelloWorld"}` | 118 | Missing From |
| 8.4 | `VALID_BLOCKCHAIN` | `VALID_ADDRESS` | `EMPTY` | `{"function": "__HelloWorld"}` | 118 | Missing Address |
| 8.5 | `VALID_BLOCKCHAIN` | `VALID_ADDRESS` | `DEPLOYED_CONTRACT_ADDR` | `EMPTY` | 118 | Missing Request |
| 8.6 | `VALID_BLOCKCHAIN` | `VALID_ADDRESS` | `NONEXIST_ADDRESS` | `{"function": "__HelloWorld"}` | 404 | Contract not found |
| 8.7 | `VALID_BLOCKCHAIN` | `VALID_ADDRESS` | `DEPLOYED_CONTRACT_ADDR` | `{"function": "NonExistent"}` | 404/400 | Method not found |
| 8.8 | `WITH_0X_BLOCKCHAIN` | `WITH_0X_ADDRESS` | `DEPLOYED_CONTRACT_ADDR` | `{"function": "__HelloWorld"}` | 200 | With 0x prefix |
| 8.9 | `VALID_BLOCKCHAIN` | `VALID_ADDRESS` | `DEPLOYED_CONTRACT_ADDR` | `{"function": "Vote", "args": ["Yes"]}` | 200 | Method with arguments |
| 8.10 | `VALID_BLOCKCHAIN` | `VALID_ADDRESS` | `DEPLOYED_CONTRACT_ADDR` | `INVALID_JSON` | 400 | Malformed JSON request |

**⚠️ Note**: `callContract` tests require a deployed contract address.

---

## Summary for Category 2: Smart Contract Methods

**Total Test Cases**: 18
- `testContract`: 10 tests
- `callContract`: 8 tests (⚠️ requires deployed contract)

**Coverage**:
- ✅ Valid contract code
- ✅ Simple and complex contracts (Voting)
- ✅ Missing parameters
- ✅ Invalid contract syntax
- ✅ Non-existent addresses
- ✅ 0x prefix handling
- ⚠️ Calling deployed contracts (needs setup)

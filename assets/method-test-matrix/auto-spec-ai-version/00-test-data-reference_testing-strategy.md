# Test Data Reference

| Variable | Value | Notes |
|----------|-------|-------|
| `VALID_BLOCKCHAIN` | `8a20baa40c45dc5055aeb26197c203e576ef389d9acb171bd62da11dc5ad72b2` | From .env |
| `VALID_ADDRESS` | `113ddeafe9f82dfadd06b0aa7f98080747c9f038e0dacfbb4a75d3f0617cbbdc` | From .env, has 100 CIRX |
| `PRIVATE_KEY` | `d4fb5b596be1c63ba5a905d7fe12003647dca96e3537d7f42c9d3310dca95670` | From .env |
| `EMPTY` | *(empty string)* | Missing parameter |
| `EMPTY_INPUT` | `` | Explicit empty input test |
| `NULL` | `null` | Null value test |
| `INVALID_ADDRESS` | `invalid` | Malformed |
| `NONEXIST_ADDRESS` | `0000000000000000000000000000000000000000000000000000000000000000` | Valid format, doesn't exist |
| `INVALID_BLOCKCHAIN` | `FakeChain` | Invalid blockchain |
| `WITH_0X_BLOCKCHAIN` | `0x8a20baa40c45dc5055aeb26197c203e576ef389d9acb171bd62da11dc5ad72b2` | Blockchain with 0x prefix |
| `WITH_0X_ADDRESS` | `0x113ddeafe9f82dfadd06b0aa7f98080747c9f038e0dacfbb4a75d3f0617cbbdc` | Address with 0x prefix |
| `UPPERCASE_ADDRESS` | `113DDEAFE9F82DFADD06B0AA7F98080747C9F038E0DACFBB4A75D3F0617CBBDC` | Uppercase hex |
| `TOO_SHORT_ADDRESS` | `113ddeafe9f8` | Only 12 chars instead of 64 |
| `TOO_LONG_ADDRESS` | `113ddeafe9f82dfadd06b0aa7f98080747c9f038e0dacfbb4a75d3f0617cbbdc00` | 66 chars instead of 64 |
| `ALL_ZEROS` | `0000000000000000000000000000000000000000000000000000000000000000` | Edge case |
| `ALL_FS` | `ffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff` | Edge case |
| `SPECIAL_CHARS` | `!@#$%^&*()` | Special characters |
| `UNICODE_CHARS` | `😊🚀🌟` | Unicode emoji test |
| `SQL_INJECTION` | `' OR 1=1 --` | SQL injection test |
| `XSS_PAYLOAD` | `<script>alert(1)</script>` | XSS payload test |
| `NULL_BYTE` | `%00` | Null byte test |
| `C_TYPE_ASSETS` | `CRC-0024,CRC-0123,CRC-0223` | Asset types for testing |
| `DEPLOYED_CONTRACT_ADDR` | `TBD` | Needs actual deployed contract address |

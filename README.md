```markdown
# Finite Field Calculator — Solidity

Solidity contract implementing finite field arithmetic (add, subtract, multiply, divide, exponentiate, inverse) over F_17. Built with Foundry.

## What's in here

`src/FiniteFieldCalculator.sol` — six functions, all working mod 17:

- `add(a, b)` — (a + b) mod P
- `sub(a, b)` — (a - b) mod P, uses additive inverse so it doesn't underflow
- `mul(a, b)` — (a * b) mod P
- `pow(base, exp)` — square-and-multiply exponentiation
- `inv(a)` — modular inverse via Fermat's Little Theorem (a^(P-2) mod P)
- `div(a, b)` — a * inv(b)

P is hardcoded to 17.

## Structure

```
contracts/

├── foundry.toml

├── lib/

├── src/FiniteFieldCalculator.sol

├── test/FiniteFieldCalculator.t.sol

└── script/DeployFiniteFieldCalculator.s.sol
```

## Build

```shell
forge build
```

## Test

```shell
forge test -vv
```

Just the fuzz tests:

```shell
forge test --match-test testFuzz -vvvv
```

## Deploy locally

```shell
anvil
```

in another terminal:

```shell
forge script script/DeployFiniteFieldCalculator.s.sol \
  --rpc-url http://127.0.0.1:8545 \
  --broadcast
```

## Checked by hand

- `inv(3) = 6` → 3 × 6 = 18 = 1 mod 17
- `pow(3, 5) = 5` → 3^5 = 243 = 14×17 + 5
- `sub(5, 9) = 13` → going back 9 from 5 wraps to 17 - 4 = 13

## Docs

https://book.getfoundry.sh/
```

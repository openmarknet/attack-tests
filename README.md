# Attack tests

Six small Solidity contracts, each with one planted mistake, a working attack and a repair. [OpenMark](https://openmark.net) uses them to test its own audit engine.

Every case answers three questions with code:

1. Does the attack work on the broken contract?
2. Does the same attack fail on the repaired one, and for the reason we expect?
3. Can ordinary users still use the repaired contract?

## Run them

You need [Foundry](https://getfoundry.sh). It downloads the right Solidity compiler on the first run, and there are no other packages to install.

```bash
forge test
```

To see every call of an attack:

```bash
forge test --match-test test_attack_works_on_bank -vvvv
```

## The six cases

| Contract | The mistake | What the attack does | Our report |
|---|---|---|---|
| [Bank](contracts/bank/Bank.sol) | It pays before it updates the balance (reentrancy) | 1 ETH goes in and 11 ETH come out | [Before](https://reports.openmark.net/bank/9af648ee/), [after](https://reports.openmark.net/bank/972b3c11/) |
| [Treasury](contracts/treasury/Treasury.sol) | Anyone may choose who is paid (missing access control) | A stranger takes all 5 ETH | [Before](https://reports.openmark.net/treasury/b85f7011/), [after](https://reports.openmark.net/treasury/ee5b304e/) |
| [Vault](contracts/vault/Vault.sol) | The share price can be raised from outside (first deposit attack) | The next saver pays 1 ETH and gets no shares | [Before](https://reports.openmark.net/vault/82db816d/), [after](https://reports.openmark.net/vault/e1182242/) |
| [SavingsPool](contracts/savingspool/SavingsPool.sol) | The same mistake with a token, spread over several functions | The attacker takes the whole deposit of the next saver, 1 token | [Before](https://reports.openmark.net/savingspool/00fd1b69/), [after](https://reports.openmark.net/savingspool/4984adec/) |
| [Pot](contracts/pot/Pot.sol) | The same mistake, although the contract refuses deposits that get no shares | The attacker takes about 0.2 ETH from a deposit of 1 ETH | [Before](https://reports.openmark.net/pot/868ec7b9/), [after](https://reports.openmark.net/pot/46a86888/) |
| [Fund](contracts/fund/Fund.sol) | The same mistake, hidden in a price function | The attacker takes about 0.2 ETH from a deposit of 1 ETH | [Before](https://reports.openmark.net/fund/5030da70/), [after](https://reports.openmark.net/fund/0a47c1b3/) |

Four of the six cases share one mistake on purpose. It is easy to recognise in its simplest form and easy to miss in the others, so the engine has to follow the money instead of matching a pattern.

## Where things are

- `contracts/` holds each contract next to its repaired version. Compare the two files to see the repair.
- `test/` holds one file per contract, with the attack and the three tests.

## What this does not show

- We wrote these contracts ourselves and planted the mistakes. They say nothing about how many mistakes the engine finds in other people's code.
- The repaired versions stop the attack shown here. They are not finished products. The repaired Vault, for example, still has no function to take money out, and our report on it says so.
- Do not deploy any of these contracts.

## Mistakes and ideas

If an attack also works on a repaired version, or a case is described wrongly, please open an issue.

## Licence

[Apache 2.0](LICENSE)

# Memecoin Rugpull Pattern Analysis

## Overview
Analysis of a soft-rugpull pattern used in memecoin scams. Unlike obvious 
honeypots, this pattern uses functions that **mimic legitimate features** 
(anti-whale protection, anti-bot launching) to trap victims.

The danger of this pattern: real projects use the same functions for 
legitimate purposes. The maliciousness only emerges from how the owner 
**combines** them.

---

## The Attack Sequence

1. Owner deploys contract, holds 100% supply, excluded from limits
2. Owner creates Uniswap LP, calls `enableTrading()`
3. Marketing pumps the token — buyers rush in
4. Price increases significantly
5. Owner calls `setMaxTx(1)` — maximum transaction reduced to near-zero
6. Buyers cannot sell — every sell transaction reverts on `amount <= maxTxAmount`
7. Owner (excluded from limits) sells entire bag into the LP
8. Result: rugpull complete, victims hold worthless tokens

---

## Malicious Functions

### setMaxTx — The Trap Mechanism
```solidity
function setMaxTx(uint256 newMax) external {
    require(msg.sender == owner, "Not owner");
    maxTxAmount = newMax;
}
```

**Why malicious:** It allows the owner to set the maxTxAmount to any value, 
including near-zero (e.g., 1 wei). Once set extremely low, no user can 
execute a sell transaction — effectively freezing all holders while the 
owner (excluded from limits) drains the liquidity pool.

### excludeFromLimits — The Owner's Escape Hatch
```solidity
function excludeFromLimits(address account, bool excluded) external {
    require(msg.sender == owner, "Not owner");
    isExcludedFromLimits[account] = excluded;
}
```

**Why malicious:** The owner controls who is bound by `maxTxAmount` and 
who isn't. Combined with `setMaxTx`, this creates an asymmetric trap: 
limits apply to victims but not to the scammer. The owner can sell freely 
while everyone else is frozen.

### recoverTokens — Unrestricted Token Drain
```solidity
function recoverTokens(address token, uint256 amount) external {
    require(msg.sender == owner, "Not owner");
    IERC20Like(token).transfer(owner, amount);
}
```

**Why malicious:** No restrictions on which token, what amount, or when. 
If users accidentally send tokens to the contract, or if any tokens 
accumulate (e.g., from fees), the owner can extract them at any time. 
Legitimate "recover" functions usually exclude the contract's own token 
and restrict timing.

---

## Why This Pattern Is Hard to Detect

These functions appear in many legitimate tokens:
- Anti-bot launching (delaying trade enablement)
- Anti-whale protection (max transaction limits)
- Excluding LP/router addresses from fees

The **same code** can be either a security feature OR a rugpull weapon. 
The difference is the owner's intent and on-chain behavior.

---

## Red Flags for Auditors

- Owner can change `maxTxAmount` to **arbitrarily small values** with no floor
- Owner is excluded from limits while users are not
- No timelock on owner functions
- No renounceOwnership called after launch
- No event emitted on critical parameter changes (silent rugpull)
- Owner has direct withdrawal capability without delay

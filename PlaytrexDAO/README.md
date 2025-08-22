# Playtrex DAO 🎮

A decentralized autonomous organization (DAO) built on the Stacks blockchain, designed specifically for gaming communities to manage collective funds and governance decisions.

## Overview

Playtrex DAO enables gaming communities to:
- Pool resources through a shared treasury
- Propose and vote on funding initiatives
- Execute community-approved disbursements
- Maintain transparent governance through blockchain technology

## Features

### 🏛️ **Decentralized Governance**
- Democratic voting system with proposal-based decision making
- Time-bound voting periods for structured deliberation
- Transparent execution of approved proposals

### 💰 **Treasury Management**
- Pooled community treasury using Playtrex tokens
- Member contributions to grow collective resources
- Secure fund disbursement through smart contracts

### 👥 **Membership System**
- Open membership - anyone can join the DAO
- Member-only privileges for proposals and voting
- Equal voting rights for all members

### 🗳️ **Proposal System**
- Create funding proposals with specific amounts and beneficiaries
- 24-hour voting periods (~144 blocks)
- Simple majority voting (support votes > oppose votes)

## Smart Contract Functions

### Public Functions

#### `join-dao()`
Join the Playtrex DAO as a member
- **Parameters:** None
- **Returns:** `(ok true)` on success
- **Access:** Public (anyone can join)

#### `contribute-treasury(amount)`
Contribute Playtrex tokens to the DAO treasury
- **Parameters:** `amount` (uint) - Number of tokens to contribute
- **Returns:** `(ok true)` on success
- **Access:** DAO members only
- **Note:** Mints new tokens to the contributor

#### `create-proposal(reward-amount, beneficiary)`
Create a new funding proposal
- **Parameters:**
  - `reward-amount` (uint) - Amount of tokens to disburse
  - `beneficiary` (principal) - Address to receive the funds
- **Returns:** `(ok proposal-id)` on success
- **Access:** DAO members only
- **Voting Period:** 144 blocks (~24 hours)

#### `vote-on-proposal(proposal-id, support)`
Cast a vote on an active proposal
- **Parameters:**
  - `proposal-id` (uint) - ID of the proposal to vote on
  - `support` (bool) - `true` for support, `false` for opposition
- **Returns:** `(ok true)` on success
- **Access:** DAO members only
- **Restrictions:** One vote per member per proposal

#### `execute-proposal(proposal-id)`
Execute a successful proposal after voting period ends
- **Parameters:** `proposal-id` (uint) - ID of the proposal to execute
- **Returns:** `(ok true)` on success
- **Requirements:**
  - Voting period must be complete
  - Support votes > oppose votes
  - Sufficient treasury balance
  - Proposal not already executed

### Read-Only Functions

#### `is-dao-member(member)`
Check if an address is a DAO member
- **Parameters:** `member` (principal) - Address to check
- **Returns:** `bool` - `true` if member, `false` otherwise

#### `get-treasury-balance()`
Get the current DAO treasury balance
- **Returns:** `uint` - Current balance of Playtrex tokens

#### `get-proposal-details(proposal-id)`
Get detailed information about a proposal
- **Parameters:** `proposal-id` (uint) - ID of the proposal
- **Returns:** Proposal object with all details or `none`

#### `get-proposal-count()`
Get the total number of proposals created
- **Returns:** `uint` - Current proposal counter

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| 201 | `err-not-member` | Caller is not a DAO member |
| 202 | `err-proposal-not-found` | Proposal ID does not exist |
| 203 | `err-voting-period-ended` | Voting period has already ended |
| 204 | `err-insufficient-treasury` | Not enough funds in treasury |
| 205 | `err-already-voted` | Member has already voted on this proposal |
| 206 | `err-voting-not-finished` | Voting period is still active |
| 207 | `err-already-executed` | Proposal has already been executed |
| 208 | `err-proposal-failed` | Proposal did not receive majority support |

## Usage Examples

### 1. Joining the DAO
```clarity
(contract-call? .playtrex-dao join-dao)
```

### 2. Contributing to Treasury
```clarity
(contract-call? .playtrex-dao contribute-treasury u1000)
```

### 3. Creating a Proposal
```clarity
(contract-call? .playtrex-dao create-proposal u500 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

### 4. Voting on a Proposal
```clarity
;; Vote in support
(contract-call? .playtrex-dao vote-on-proposal u1 true)
;; Vote in opposition
(contract-call? .playtrex-dao vote-on-proposal u1 false)
```

### 5. Executing a Proposal
```clarity
(contract-call? .playtrex-dao execute-proposal u1)
```

## Deployment Instructions

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Stacks wallet for deployment
- STX tokens for deployment fees

### Steps
1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd playtrex-dao
   ```

2. **Test the contract**
   ```bash
   clarinet test
   ```

3. **Deploy to testnet**
   ```bash
   clarinet deploy --testnet
   ```

4. **Deploy to mainnet**
   ```bash
   clarinet deploy --mainnet
   ```

## Security Considerations

### ✅ **Security Features**
- Member-only access controls
- One vote per member per proposal
- Time-bound voting periods
- Majority vote requirement
- Treasury balance verification

### ⚠️ **Important Notes**
- **Open Membership:** Anyone can join the DAO - consider implementing additional membership criteria if needed
- **Token Minting:** The `contribute-treasury` function mints new tokens - consider implementing token caps or alternative funding mechanisms
- **Simple Majority:** Proposals pass with any majority - consider implementing quorum requirements
- **No Proposal Limits:** Members can create unlimited proposals - consider implementing cooldown periods

### 🔒 **Best Practices**
- Regularly audit proposal beneficiaries
- Monitor treasury balance and contributions
- Implement additional governance mechanisms as the community grows
- Consider implementing proposal categories or spending limits

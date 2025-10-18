### Sports Fan Engagement Rewards Smart Contract

A comprehensive Clarity smart contract for managing sports fan engagement through a points-based rewards system. Built for the Stacks blockchain, this contract enables teams to track fan activities and reward loyal supporters.

## Overview

This smart contract provides a complete fan engagement platform where sports organizations can:

- Register and manage fans
- Track multiple engagement types (attendance, social media, purchases)
- Create and manage teams, events, and rewards
- Implement a flexible points system with configurable multipliers


## Key Features

### Fan Management

- **Registration System**: Fans can self-register with unique profiles
- **Team Membership**: Fans can join multiple teams
- **Activity Tracking**: Comprehensive tracking of attendance, social shares, and purchases
- **Points Balance**: Real-time points accumulation and redemption


### Engagement Tracking

- **Event Attendance**: Record attendance with configurable point multipliers
- **Social Sharing**: Reward fans for promoting teams on social media
- **Purchase Rewards**: Earn points based on merchandise or ticket purchases
- **Duplicate Prevention**: Built-in checks to prevent double-counting


### Rewards System

- **Flexible Rewards**: Create custom rewards with point requirements
- **Inventory Management**: Track available quantities and claims
- **Redemption History**: Complete audit trail of all reward claims
- **Active/Inactive Toggle**: Enable or disable rewards dynamically


### Administrative Controls

- **Team Creation**: Set up multiple teams with unique identifiers
- **Event Management**: Create events with custom point multipliers
- **Points Configuration**: Adjust point values for different activities
- **Status Management**: Activate or deactivate fans, rewards, and events


## Data Structures

### Fan Profile

```plaintext
{
  points: uint,              // Current redeemable points
  total-earned: uint,        // Lifetime points earned
  attendance-count: uint,    // Number of events attended
  social-shares: uint,       // Social media engagements
  purchases: uint,           // Total purchases made
  registered-at: uint,       // Block height of registration
  active: bool              // Account status
}
```

### Reward

```plaintext
{
  name: string-ascii,        // Reward name (max 100 chars)
  description: string-ascii, // Details (max 200 chars)
  points-required: uint,     // Cost in points
  available: uint,           // Remaining inventory
  total-claimed: uint,       // Total redemptions
  active: bool              // Availability status
}
```

### Event

```plaintext
{
  name: string-ascii,        // Event name
  team-id: uint,            // Associated team
  date: uint,               // Event date
  points-multiplier: uint,  // Bonus multiplier (1x, 2x, etc.)
  active: bool             // Event status
}
```

## Core Functions

### Fan Functions

**`register-fan`**

- Registers a new fan account
- Returns: `(ok true)` or error if already registered


**`join-team (team-id uint)`**

- Joins a specific team
- Requires: Active fan account and valid team


**`record-attendance (event-id uint)`**

- Records attendance at an event
- Calculates points with multiplier
- Prevents duplicate check-ins


**`record-social-share`**

- Awards points for social media engagement
- Default: 50 points per share


**`record-purchase (amount uint)`**

- Awards points based on purchase amount
- Default: 10 points per unit


**`redeem-reward (reward-id uint)`**

- Redeems a reward using points
- Validates sufficient points and availability


### Admin Functions (Owner Only)

**`create-team (team-id uint) (name string-ascii)`**

- Creates a new team


**`create-reward (reward-id uint) (name string-ascii) (description string-ascii) (points-required uint) (available uint)`**

- Creates a new redeemable reward


**`create-event (event-id uint) (name string-ascii) (team-id uint) (date uint) (points-multiplier uint)`**

- Creates a new event with point multiplier


**`update-points-config (attendance uint) (social uint) (purchase uint)`**

- Updates base point values for activities


**`toggle-fan-status (fan principal)`**

- Activates or deactivates a fan account


**`toggle-reward-status (reward-id uint)`**

- Enables or disables a reward


### Read-Only Functions

- `get-fan-info (fan principal)` - Retrieve complete fan profile
- `get-fan-points (fan principal)` - Get current point balance
- `get-team-info (team-id uint)` - Team details
- `get-reward-info (reward-id uint)` - Reward details
- `get-event-info (event-id uint)` - Event details
- `is-fan-registered (fan principal)` - Check registration status
- `check-event-attendance (fan principal) (event-id uint)` - Verify attendance


## Usage Examples

### Deploy and Initialize

```plaintext
;; Deploy contract (owner automatically set to deployer)

;; Create a team
(contract-call? .fan-rewards create-team u1 "Lakers")

;; Create an event with 2x points
(contract-call? .fan-rewards create-event u1 "Season Opener" u1 u1000 u2)

;; Create a reward
(contract-call? .fan-rewards create-reward u1 "Team Jersey" "Official team jersey" u500 u100)
```

### Fan Interaction

```plaintext
;; Register as a fan
(contract-call? .fan-rewards register-fan)

;; Join a team
(contract-call? .fan-rewards join-team u1)

;; Record attendance (earns 200 points with 2x multiplier)
(contract-call? .fan-rewards record-attendance u1)

;; Share on social media (earns 50 points)
(contract-call? .fan-rewards record-social-share)

;; Redeem reward
(contract-call? .fan-rewards redeem-reward u1)
```

## Error Codes

- `u100` - Owner-only function
- `u101` - Resource not found
- `u102` - Already exists
- `u103` - Insufficient points
- `u104` - Invalid amount
- `u105` - Unauthorized
- `u106` - Inactive account/resource


## Security Features

- **Owner Authorization**: Critical functions restricted to contract owner
- **Input Validation**: All inputs validated before processing
- **Duplicate Prevention**: Checks prevent double-counting activities
- **Active Status**: Ability to disable accounts or rewards
- **Immutable History**: All transactions recorded on blockchain


## Configuration

Default point values (adjustable by owner):

- Attendance: 100 points
- Social Share: 50 points
- Purchase: 10 points per unit

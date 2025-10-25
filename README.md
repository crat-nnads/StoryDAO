# StoryDAO

A decentralized platform for collaborative storytelling where users can create stories, contribute plot elements, vote on contributions, and shape narratives together on the Stacks blockchain.

## Overview

StoryDAO is an interactive storytelling protocol that enables collaborative plot development through a decentralized governance model. Writers can initiate stories, community members can propose plot elements, and the community collectively decides which contributions become part of the official narrative through a voting mechanism.

## Features

- **Story Creation**: Create new collaborative stories with custom titles and genres
- **Collaborative Contributions**: Community members can propose plot elements (up to 500 characters)
- **Democratic Voting**: Vote on proposed contributions to shape the narrative direction
- **Automatic Acceptance**: Contributions automatically accepted after reaching vote threshold
- **Creator Control**: Story creators can manually accept contributions or lock/unlock stories
- **Contribution Tracking**: Monitor user participation and contribution counts per story
- **Contributor Recognition**: Track all contributors who have participated in each story

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Version**: 1.0.0
- **Contract File**: `StoryDAO_contract/contracts/StoryDAO.clar`

### Data Structures

#### Stories
```clarity
{
  story-id: uint,
  creator: principal,
  title: string-ascii 100,
  genre: string-ascii 50,
  is-active: bool,
  created-at: uint,
  total-contributions: uint
}
```

#### Story Contributions
```clarity
{
  contribution-id: uint,
  story-id: uint,
  contributor: principal,
  content: string-utf8 500,
  votes-for: uint,
  votes-against: uint,
  is-accepted: bool,
  created-at: uint,
  position: uint
}
```

### Constants

- **Minimum Votes to Accept**: 3 votes required for automatic contribution acceptance
- **Error Codes**:
  - `u100`: Owner only operation
  - `u101`: Resource not found
  - `u102`: Unauthorized action
  - `u103`: Already voted
  - `u104`: Story locked
  - `u105`: Invalid contribution
  - `u106`: Insufficient votes

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity development environment
- Node.js (v14 or higher)
- Stacks wallet for deployment

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd StoryDAO
```

2. Install Clarinet (if not already installed):
```bash
# macOS
brew install clarinet

# Other platforms - visit https://github.com/hirosystems/clarinet
```

3. Navigate to the contract directory:
```bash
cd StoryDAO_contract
```

4. Check contract syntax:
```bash
clarinet check
```

5. Run tests:
```bash
clarinet test
```

## Usage Examples

### Creating a Story

```clarity
(contract-call? .StoryDAO create-story "The Digital Frontier" "Science Fiction")
;; Returns: (ok u1) - story ID
```

### Contributing to a Story

```clarity
(contract-call? .StoryDAO contribute-to-story
  u1
  u"The spaceship entered the wormhole, disappearing into the unknown.")
;; Returns: (ok u1) - contribution ID
```

### Voting on a Contribution

```clarity
;; Vote in favor
(contract-call? .StoryDAO vote-on-contribution u1 true)

;; Vote against
(contract-call? .StoryDAO vote-on-contribution u1 false)
;; Returns: (ok true)
```

### Accepting a Contribution

```clarity
;; Manual acceptance by creator or automatic after 3+ votes
(contract-call? .StoryDAO accept-contribution u1)
;; Returns: (ok true)
```

### Toggling Story Status

```clarity
;; Lock or unlock a story (creator only)
(contract-call? .StoryDAO toggle-story-status u1)
;; Returns: (ok true)
```

### Reading Story Data

```clarity
;; Get story details
(contract-call? .StoryDAO get-story u1)

;; Get contribution details
(contract-call? .StoryDAO get-contribution u1)

;; Get user's vote
(contract-call? .StoryDAO get-user-vote u1 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)

;; Get user contribution count
(contract-call? .StoryDAO get-user-contribution-count
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM
  u1)

;; Check if user is a contributor
(contract-call? .StoryDAO is-story-contributor
  u1
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)

;; Get total story count
(contract-call? .StoryDAO get-story-count)

;; Get total contribution count
(contract-call? .StoryDAO get-contribution-count)

;; Get vote threshold
(contract-call? .StoryDAO get-vote-threshold)
```

## Contract Functions Documentation

### Public Functions

#### create-story
Creates a new collaborative story.

**Parameters**:
- `title` (string-ascii 100): Story title
- `genre` (string-ascii 50): Story genre

**Returns**: `(ok uint)` - The new story ID

**Authorization**: Any user

---

#### contribute-to-story
Submits a plot element contribution to an active story.

**Parameters**:
- `story-id` (uint): ID of the target story
- `content` (string-utf8 500): Plot element content

**Returns**: `(ok uint)` - The new contribution ID

**Authorization**: Any user (story must be active)

**Errors**:
- `err-not-found` (u101): Story does not exist
- `err-story-locked` (u104): Story is not active

---

#### vote-on-contribution
Casts a vote on a contribution.

**Parameters**:
- `contribution-id` (uint): ID of the contribution
- `vote-for` (bool): true for upvote, false for downvote

**Returns**: `(ok true)`

**Authorization**: Any user (one vote per contribution)

**Errors**:
- `err-not-found` (u101): Contribution does not exist
- `err-already-voted` (u103): User has already voted on this contribution

---

#### accept-contribution
Accepts a contribution and adds it to the official story.

**Parameters**:
- `contribution-id` (uint): ID of the contribution to accept

**Returns**: `(ok true)`

**Authorization**: Story creator OR automatic if votes-for >= 3

**Errors**:
- `err-not-found` (u101): Contribution or story does not exist
- `err-unauthorized` (u102): Caller is not creator and insufficient votes

---

#### toggle-story-status
Locks or unlocks a story to prevent/allow new contributions.

**Parameters**:
- `story-id` (uint): ID of the story

**Returns**: `(ok true)`

**Authorization**: Story creator only

**Errors**:
- `err-not-found` (u101): Story does not exist
- `err-unauthorized` (u102): Caller is not the story creator

---

### Read-Only Functions

#### get-story
Retrieves story details by ID.

**Parameters**: `story-id` (uint)

**Returns**: `(ok (optional {...}))` - Story data or none

---

#### get-contribution
Retrieves contribution details by ID.

**Parameters**: `contribution-id` (uint)

**Returns**: `(ok (optional {...}))` - Contribution data or none

---

#### get-user-vote
Retrieves a user's vote on a specific contribution.

**Parameters**:
- `contribution-id` (uint)
- `voter` (principal)

**Returns**: `(ok (optional {vote: bool}))` - Vote data or none

---

#### get-user-contribution-count
Gets the number of contributions a user has made to a specific story.

**Parameters**:
- `user` (principal)
- `story-id` (uint)

**Returns**: `(ok (optional {contribution-count: uint}))` - Count or none

---

#### is-story-contributor
Checks if a user has contributed to a story.

**Parameters**:
- `story-id` (uint)
- `user` (principal)

**Returns**: `(ok bool)` - true if contributor, false otherwise

---

#### get-story-count
Returns the total number of stories created.

**Returns**: `(ok uint)` - Total story count

---

#### get-contribution-count
Returns the total number of contributions made across all stories.

**Returns**: `(ok uint)` - Total contribution count

---

#### get-vote-threshold
Returns the minimum votes required for automatic acceptance.

**Returns**: `(ok uint)` - Vote threshold (currently 3)

## Deployment Guide

### Local Development

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy contract in console:
```clarity
::deploy_contract StoryDAO
```

3. Test contract functions:
```clarity
(contract-call? .StoryDAO create-story "Test Story" "Fantasy")
```

### Testnet Deployment

1. Configure Clarinet settings for testnet:
```bash
clarinet integrate
```

2. Deploy to testnet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

### Mainnet Deployment

1. Review and audit the contract thoroughly
2. Configure mainnet settings in `Clarinet.toml`
3. Deploy using Clarinet:
```bash
clarinet deployments generate --mainnet
clarinet deployments apply --mainnet
```

## Security Notes

### Access Control

- **Story Creation**: Open to all users
- **Contributions**: Limited to active stories only
- **Voting**: One vote per user per contribution
- **Acceptance**: Requires creator permission OR 3+ community votes
- **Story Status**: Only the story creator can lock/unlock their story

### Best Practices

1. **Vote Manipulation**: The contract prevents double-voting through the `contribution-votes` map
2. **Content Validation**: Contributions are limited to 500 UTF-8 characters
3. **Story Integrity**: Creators can lock stories to prevent unwanted modifications
4. **Position Tracking**: Contributions maintain order through position tracking
5. **Immutability**: Accepted contributions cannot be removed (only stories can be locked)

### Known Limitations

- No mechanism to remove or edit contributions once submitted
- Story titles are limited to ASCII characters (100 max)
- Content is limited to 500 UTF-8 characters per contribution
- No built-in content moderation features
- No token incentives for quality contributions (can be added in future versions)

### Audit Recommendations

Before mainnet deployment:
1. Conduct a professional security audit
2. Test extensively on testnet with multiple users
3. Implement comprehensive unit and integration tests
4. Consider adding emergency pause functionality
5. Implement content moderation mechanism if needed
6. Add economic incentives for quality contributions

## License

This project is provided as-is for educational and development purposes. Please ensure you have appropriate licensing before commercial use.

## Contributing

Contributions to improve StoryDAO are welcome. Please ensure all changes include appropriate tests and documentation updates.

## Support

For issues, questions, or contributions, please open an issue in the project repository.

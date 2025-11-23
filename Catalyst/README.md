# Catalyst - Bitcoin-Secured Ecosystem for Transparent Community Funding and Decisions

Catalyst is a decentralized funding framework built on Stacks that enables communities to submit funding proposals, allocate capital transparently, and execute collective funding decisions through immutable, Bitcoin-backed mechanisms.

## Overview

Catalyst leverages Stacks' Bitcoin-native architecture to create trustless funding infrastructure for community-driven projects. Funders contribute STX tokens to gain allocation influence, submit funding proposals for community consideration, and collectively determine funded projects through transparent allocation—all secured by Bitcoin finality.

## Features

**Contribution-Based Allocation Influence**: Funders contribute STX tokens to gain allocation influence proportional to their contribution. One token equals one unit of funding influence on proposals.

**Funding Proposal System**: Community members with sufficient contribution (1M microSTX minimum) can submit funding proposals with comprehensive details and categorization for community consideration.

**Time-Bounded Allocation Periods**: Each proposal runs for approximately 7 days (~1008 blocks). Funders allocate "favor" or "oppose" using their contributed tokens. Results determined by majority consensus.

**Immutable Funding Records**: All funding proposals, allocations, and outcomes immutably recorded on the Stacks blockchain, ensuring transparency and preventing manipulation.

**Shared Funding Pool**: Community funding pools accumulate and distribute capital based on funded proposals, with all transactions permanently recorded on-chain.

**Flexible Funder Participation**: Funders maintain full control over their contributions, able to increase and withdraw amounts based on involvement levels.

## Contract Functions

### Public Functions

`submit-funding-proposal (name details category)` - Submit a new funding proposal for community allocation. Requires minimum contribution threshold.

`contribute-to-funding (amount)` - Contribute STX tokens to gain allocation influence and funding participation rights.

`allocate-funding (proposal-ref direction)` - Allocate "favor" or "oppose" on an active funding proposal.

`finalize-funding-proposal (proposal-ref)` - Tally allocations and determine proposal funding outcome after allocation period expires.

`withdraw-contribution (amount)` - Withdraw contributed STX tokens.

### Read-Only Functions

`inspect-funding-proposal (proposal-ref)` - Retrieve funding proposal details and allocation tallies.

`inspect-funder-allocation (proposal-ref funder)` - Check funder's allocation and contribution used on a proposal.

`inspect-funder-contribution (funder)` - View funder's contributed tokens and participation history.

`inspect-total-contributions` - View total STX contributed to funding ecosystem.

`inspect-proposal-count` - View total number of funding proposals submitted.

## Architecture

**Smart Contract Foundation**: Funding logic implemented in Clarity, enabling trustless proposal and allocation mechanics.

**Bitcoin Settlement Layer**: All funding decisions finalized on Stacks with Bitcoin-backed cryptographic assurance.

**Transparent Ledger**: Proposals, allocations, and contributions permanently stored on-chain for complete auditability.

**Modular Components**: Clean separation of funding allocation, pool management, and contribution tracking.

## Security Considerations

**Economic Barriers to Frivolous Proposals**: Minimum contribution requirement prevents spam and frivolous funding requests.

**Immutable Allocation Windows**: Fixed allocation periods prevent manipulation or surprise allocations.

**Complete Audit Trail**: All decisions permanently recorded, enabling full transparency and accountability.

**Access Control**: Only contributing funders can allocate or submit proposals.

**Duplicate Allocation Prevention**: Allocation tracking prevents funders from allocating multiple times on single proposals.

## Funding Proposal Categories

**startup-fund**: Early-stage project and startup funding

**infrastructure-fund**: Community infrastructure and foundational development

**research-fund**: Research initiatives and knowledge advancement

## Roadmap

- Allocation delegation and proxy allocation systems
- Multi-signature approval for high-value proposals
- Automated fund distribution and vesting schedules
- Bitcoin DeFi ecosystem integrations
- Funding dashboard and allocation portal
- Advanced allocation mechanisms (weighted allocation, delegated allocation)

## Contributing

Contributions welcome! Submit issues and pull requests to enhance Catalyst.

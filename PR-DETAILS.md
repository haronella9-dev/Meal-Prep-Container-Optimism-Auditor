## Overview

This PR introduces a blockchain-based meal prep accountability system that tracks the reality gap between Sunday meal prep optimism and Wednesday takeout reality. Two smart contracts work together to provide transparent tracking of food preparation intentions versus actual outcomes.

## Contracts Implemented

### container-graveyard-census.clar (291 lines)

A comprehensive tracking system for meal prep containers from fresh preparation to forgotten fridge resident.

**Core Functionality:**
- Register containers with labels, prep dates, and intended consumption timelines
- Update container status through lifecycle stages: fresh → aging → forgotten → disposed/consumed
- Track per-user and global statistics on container utilization
- Calculate success rates based on consumed vs wasted containers
- Check if containers are overdue based on intended consumption days

**Key Features:**
- 5 distinct container statuses for accurate lifecycle tracking
- User isolation - each user manages their own containers
- Automatic statistics calculation including success rates
- Time-based analytics for container abandonment patterns
- Read-only functions for safe querying without state changes

**Data Structures:**
- Container records with owner, label, dates, location, and status
- User-level statistics tracking creation, consumption, and waste
- Global counters for system-wide analytics

### grocery-to-garbage-time-delta.clar (382 lines)

Measures the time delta between optimistic grocery purchases and realistic disposal, with support for healthy eating declarations.

**Core Functionality:**
- Log grocery purchases with item details and expected freshness
- Record disposal events and calculate waste time in blocks
- Track item consumption for positive outcomes
- Make "eating healthy this week" declarations with accountability
- Update item status through freshness stages

**Key Features:**
- 5 item status levels from fresh to consumed
- Automatic calculation of waste rates and average waste times
- Declaration system to track optimistic health commitments
- Per-user waste analytics and pattern tracking
- Time-based expiration checking

**Data Structures:**
- Grocery item records with purchase dates and disposal tracking
- User statistics including waste rates and average waste times
- Declaration records linking health commitments to actual behavior
- Waste block calculations for time delta analysis

## Technical Implementation

**Clarity Best Practices:**
- No cross-contract calls or trait dependencies
- Proper error handling with descriptive error codes
- Input validation on all public functions
- Safe arithmetic with explicit overflow consideration
- User authorization checks on all state-modifying operations
- Read-only functions for gas-efficient queries

**Security Considerations:**
- All data is user-owned and isolated
- Authorization checks prevent unauthorized modifications
- No admin privileges or centralized control
- Input bounds checking (e.g., max 365 days for containers, 30 days for groceries)

## Use Cases

1. **Personal Accountability**: Track meal prep habits and identify waste patterns
2. **Waste Reduction**: Monitor and reduce food waste with data-driven insights
3. **Habit Formation**: Use blockchain accountability to build better eating habits
4. **Budget Awareness**: Understand the financial impact of unused food
5. **Community Goals**: Compare anonymized metrics with others for motivation

## Testing

Both contracts have been validated with `clarinet check` and pass syntax verification. The contracts include comprehensive test scaffolding for TypeScript-based testing.

## Statistics & Analytics

Both contracts provide multiple levels of analytics:

**User Level:**
- Individual tracking of items/containers
- Personal success and waste rates
- Average waste times
- Historical patterns

**Global Level:**
- System-wide statistics
- Aggregate waste rates
- Total declarations made
- Community benchmarks

## Future Enhancements

- Integration with meal planning applications
- Mobile-friendly interface for quick status updates
- Analytics dashboard for visualization
- Community challenges and comparisons
- Rewards for waste reduction achievements

## Code Quality

- Clean, readable Clarity syntax
- Comprehensive inline documentation
- Logical function organization (private, public, read-only)
- Consistent naming conventions
- Type safety with Clarity's strong typing

---

This implementation provides a solid foundation for blockchain-based meal prep accountability, with room for future enhancements and integrations.

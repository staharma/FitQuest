# FitQuest - Blockchain Fitness Tracker

## Overview
FitQuest is a decentralized fitness tracking platform that rewards users with FQT tokens for completing workouts. Track your progress, compete in fitness challenges, and earn rewards for staying active.

## Features

### 🏃 Workout Tracking
- Log workouts across multiple categories: cardio, strength, flexibility, endurance
- Track calories burned and workout duration
- Earn FQT tokens automatically for each workout

### 🏆 Fitness Quests
- Create community fitness challenges
- Set calorie goals and time limits
- Join quests and compete with other athletes

### 💰 Token Rewards
- **Cardio**: 3 FQT per workout
- **Strength**: 4 FQT per workout
- **Flexibility**: 2.5 FQT per workout
- **Endurance**: 3.5 FQT per workout

## Smart Contract Functions

### Public Functions
- `record-workout` - Log a workout and earn rewards
- `launch-quest` - Create a new fitness challenge
- `join-quest` - Join an existing fitness challenge
- `set-athlete-name` - Update your athlete profile name

### Read-Only Functions
- `check-balance` - View your FQT token balance
- `get-athlete` - Get athlete profile data
- `get-workout` - Retrieve workout log details
- `get-quest` - View fitness quest information

### Admin Functions
- `validate-workout` - Verify and approve workout logs

## Getting Started

1. Deploy the contract to Stacks blockchain
2. Start logging workouts using `record-workout`
3. Earn FQT tokens automatically
4. Join or create fitness quests to compete with others

## Token Details
- **Name**: FitQuest Token
- **Symbol**: FQT
- **Max Supply**: 50,000 FQT
- **Decimals**: 6

## Example Usage

```clarity
;; Log a cardio workout
(contract-call? .fitquest record-workout "cardio" "Morning run 5km" u500 u30)

;; Create a fitness quest
(contract-call? .fitquest launch-quest "30 Day Burn Challenge" u15000 u30)

;; Join a quest
(contract-call? .fitquest join-quest u1)
```
# Educational Video Streaming

This project implements a blockchain-based content delivery system for educational institutions. The content-manager smart contract enables instructors to upload lectures, manage live streams, and track comprehensive viewer engagement metrics—all with transparent on-chain records.

## How It Works

Instructors can upload video content by providing a title and duration. The system immediately creates an immutable record and assigns a unique content ID. Viewers record their watch history, including time spent and completion percentage. The contract automatically aggregates statistics for each creator, showing total views, content count, and cumulative watch time.

## Key Capabilities

- Upload educational content with metadata persistence
- Record viewer engagement with watch-time tracking
- Launch and manage live streaming sessions
- Generate creator analytics from aggregated view data
- Query individual viewer history per content piece
- Track active and completed streams

## Technical Approach

The implementation uses Clarity data maps to store content metadata and viewer interactions. Each content piece and live stream receives a sequential ID from dedicated counters. Creator stats are maintained in a separate map, making it efficient to retrieve performance data. The contract validates input data and ensures broadcasters can only terminate their own streams.

## Educational Use Case

Universities and online learning platforms often need verifiable proof of content delivery and student engagement. This contract provides that transparency—every view, every interaction gets recorded on-chain. Educators can see exactly how their lectures are being consumed, identify which segments keep viewers engaged, and optimize future content delivery.

## Future Improvements

Coupon systems for premium content would add monetization capabilities. Interactive quizzes embedded in video playback could drive engagement metrics. Multi-instructor collaboration features would enable co-taught courses with shared analytics dashboards.

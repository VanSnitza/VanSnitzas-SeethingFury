# VanSnitzas-SeethingFury

An enhanced Elder Scrolls Online addon for tracking Seething Fury buff stacks and duration.

## Features

- **Visual Progress Ring**: Shows remaining buff duration with customizable colors
- **Stack Counter**: Displays current Seething Fury stacks (1-3) with color coding
- **Smart Reset**: Automatically resets when Molten Whip is used or buff expires
- **Position Mode**: 3-minute positioning mode for easy UI placement
- **Customizable Colors**: Separate colors for high time vs warning time
- **Combat-Only Mode**: Option to show UI only during combat
- **Scalable UI**: Adjustable size and transparency

## Installation

1. Download the addon files
2. Extract to `Documents\Elder Scrolls Online\live\AddOns\VanSnitzas-SeethingFury\`
3. Enable in ESO addon menu
4. Configure settings via Settings > Addons > VanSnitza's Seething Fury Tracker

## Settings

- **Show Time**: Toggle remaining time display
- **Show Stack**: Toggle stack counter display  
- **Show Only in Combat**: Only display during combat
- **Warning Time Threshold**: When to switch to warning colors (default: 4 seconds)
- **High Time Color**: Color when time remaining > threshold (default: green)
- **Warning Time Color**: Color when time remaining < threshold (default: red)
- **Position Mode**: Temporary positioning mode with 3-minute countdown

## Technical Details

- **API Version**: 101046, 101047
- **Dependencies**: LibAddonMenu-2.0
- **SavedVariables**: VSSFSaved
- **Author**: @VanSnitza
- **Version**: 1.2.0

## Based On

This addon is based on BSCs-DKSeethingFury with significant enhancements:
- Enhanced UI with progress ring texture
- Advanced color system with customizable warning thresholds
- Position mode for easy UI placement
- Improved event handling and stack management

## License

This addon is provided as-is for the Elder Scrolls Online community.
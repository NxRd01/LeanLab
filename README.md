# LeanLab iOS App

A SwiftUI iOS application for tracking fat loss and calculating daily calorie targets to reach weight goals by a specific date.

## Features

### Core Functionality
- **Calorie Target Calculator**: Automatically calculates daily calorie intake needed to reach your goal weight by your target date
- **Weight Logging**: Track your weight with timestamps, body fat percentage, and notes
- **Progress Tracking**: Visual progress bar and percentage toward goal
- **Projections**: See projected completion date based on current deficit

### Calculations
- **BMR (Basal Metabolic Rate)**: Using Mifflin-St Jeor Equation
- **TDEE (Total Daily Energy Expenditure)**: Based on activity level
- **Daily Deficit**: Automatically calculated to meet goal deadline
- **Weekly Weight Loss Projection**: Based on current calorie deficit
- **BMI Calculator**: With category indicators

### Data Persistence
- User profile saved locally
- Weight history with full entry log
- All data stored using UserDefaults (can be upgraded to Core Data)

## Screenshots

### Dashboard
- Large calorie target display
- Progress visualization
- Quick stats (BMI, BMR, weekly loss projection)
- Recent weigh-ins

### Profile Setup
- Personal info (name, gender, age, height)
- Weight goals (current, target, target date)
- Activity level selection
- Real-time calculation updates

### Weight Entry
- Quick weight logging
- Body fat percentage (optional)
- Notes for context
- Change indicator from last entry

## Installation

### Requirements
- iOS 16.0+
- Xcode 15.0+
- Swift 5.0+

### Setup
1. Clone the repo: `git clone https://github.com/NxRd01/LeanLab.git`
2. Open `LeanLab.xcodeproj` in Xcode
3. Select your target device/simulator
4. Build and run (⌘+R)

## Project Structure

```
LeanLab/
├── LeanLab/
│   ├── LeanLabApp.swift                 # App entry point
│   ├── Models/
│   │   └── UserProfile.swift            # Data models
│   ├── Views/
│   │   ├── DashboardView.swift          # Main dashboard
│   │   ├── ProfileEditView.swift        # Profile setup
│   │   └── WeightEntrySheet.swift       # Weight logging
│   ├── ViewModels/
│   │   └── ProfileViewModel.swift       # Business logic
│   └── Services/
│       ├── CalorieCalculator.swift      # Calculation engine
│       └── DataService.swift            # Data persistence
├── LeanLab.xcodeproj/                   # Xcode project
└── README.md
```

## How It Works

### Calorie Calculation

The app uses the following formula to calculate your daily calorie target:

1. **Calculate BMR** (Basal Metabolic Rate)
   - Men: `10 × weight(kg) + 6.25 × height(cm) - 5 × age + 5`
   - Women: `10 × weight(kg) + 6.25 × height(cm) - 5 × age - 161`

2. **Calculate TDEE** (Total Daily Energy Expenditure)
   - `TDEE = BMR × Activity Multiplier`
   - Sedentary: 1.2 | Light: 1.375 | Moderate: 1.55 | Active: 1.725 | Extreme: 1.9

3. **Calculate Required Deficit**
   - `Total Deficit Needed = kg to Lose × 7700 calories`
   - `Daily Deficit = Total Deficit ÷ Days Until Target`

4. **Safety Limits**
   - Maximum deficit capped at 1000 calories/day
   - Minimum calories: 1500 (men), 1200 (women)

### Example

If you want to lose 10 kg in 90 days:
- Total deficit needed: 10 × 7700 = 77,000 calories
- Daily deficit: 77,000 ÷ 90 = 856 calories/day
- If your TDEE is 2500, target = 2500 - 856 = 1644 calories/day

## Customization

### Changing Defaults
Edit the `UserProfile` initializer in `UserProfile.swift`:

```swift
init(...) {
    // Modify default values here
    self.age = 25  // Default age
    self.heightCm = 170  // Default height
    // etc.
}
```

### Adding More Stats
Extend the `CalorieCalculator` service with additional formulas:
- Body fat estimation (Navy method included)
- Lean body mass calculation
- Macronutrient recommendations

## Future Enhancements

- [ ] Charts for weight history visualization
- [ ] Photo progress tracking
- [ ] iCloud sync across devices
- [ ] Apple Health integration
- [ ] Notification reminders for weigh-ins
- [ ] Export data to CSV
- [ ] Dark mode support
- [ ] Widget for home screen

## Privacy

All data is stored locally on your device using UserDefaults. No data is transmitted to any server.

## License

MIT License - Feel free to modify and distribute.

## Credits

- Built with SwiftUI
- Mifflin-St Jeor Equation for BMR calculation
- U.S. Navy Body Fat Formula

# Insurance Cost Predictor Flutter App

A Flutter application that predicts insurance costs using a machine learning API.

## Features

- **Home Page**: Welcome screen with navigation to prediction
- **Prediction Page**: Form with 9 input fields matching the API schema
- **API Integration**: Connects to the regression analysis API
- **Error Handling**: Network errors, validation, and API errors
- **Clean UI**: Responsive design with proper spacing and validation

## Project Structure

```
lib/
├── main.dart              # App entry point and routing
├── pages/
│   ├── home_page.dart     # Welcome screen
│   └── prediction_page.dart # Main prediction form
└── services/
    └── api_service.dart   # HTTP API calls
```

## API Integration

- **Base URL**: https://regression-analysis-project.onrender.com
- **Endpoint**: POST /predict
- **Input Fields**: age, sex, bmi, children, smoker, region (northeast/northwest/southeast/southwest)
- **Output**: predicted_insurance_cost

## How to Run

1. **Install Dependencies**:
   ```bash
   flutter pub get
   ```

2. **Run the App**:
   ```bash
   flutter run
   ```

3. **For Web**:
   ```bash
   flutter run -d chrome
   ```

4. **For Android/iOS**:
   - Connect device or start emulator
   - Run `flutter run`

## Usage

1. Launch the app
2. Tap "Go to Prediction" on the home screen
3. Fill in all required fields:
   - Age (number)
   - Sex (dropdown: male/female)
   - BMI (decimal number)
   - Number of Children (number)
   - Smoker (dropdown: yes/no)
   - Region (dropdown: northeast/northwest/southeast/southwest)
4. Tap "Predict" to get the insurance cost prediction
5. View the result in the display box at the bottom

## Input Validation

- All fields are required
- Age and Children must be valid integers
- BMI must be a valid decimal number
- Dropdowns prevent invalid selections
- Network errors are handled gracefully

## Dependencies

- `flutter`: SDK
- `http: ^1.1.0`: For API calls
- `cupertino_icons`: iOS-style icons

## Notes

- The app automatically converts region selection to the required binary flags for the API
- Loading indicator shows during API calls
- Results are displayed with proper formatting and error styling
- Form validation prevents submission of invalid data
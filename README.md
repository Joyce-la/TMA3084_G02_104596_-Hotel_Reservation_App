# hotel_reservation_app

[![CI](https://github.com/Joyce-la/TMA3084_G02_104596_-Hotel_Reservation_App/actions/workflows/ci.yml/badge.svg)](https://github.com/Joyce-la/TMA3084_G02_104596_-Hotel_Reservation_App/actions/workflows/ci.yml)

A new Flutter-based Hotel Reservation Application developed for TMA3084 SELab.

## Features

- Guest name and phone number input
- Check-in date selection
- Number of guests selection
- Room type selection (Single, Double, Family)
- Optional breakfast selection
- Hotel policy acceptance
- Booking form validation
- Expandable room information panels
- SnackBar booking confirmation

## Technologies Used

- Flutter
- Dart
- GitHub
- GitHub Actions

## Testing

The application includes 22 automated tests:

- 15 unit tests
- 7 widget tests

### Code Coverage

| Measurement | Result |
|---|---:|
| Lines Found | 151 |
| Lines Hit | 141 |
| Line Coverage | 93.4% |
| Minimum Required | 60% |

## CI/CD

GitHub Actions automatically performs:

1. Flutter dependency installation
2. Static code analysis
3. Automated testing
4. Code coverage verification
5. Coverage report artifact upload

## Known Limitations

- Booking information is not saved to a database.
- The application currently provides a prototype booking flow.

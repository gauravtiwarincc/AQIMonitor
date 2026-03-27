# AQI Monitor App

## Overview

AQI Monitor is an iOS application that displays the Air Quality Index (AQI) based on the user’s current location or a selected region on the map.
Users can also save locations, assign nicknames, and view AQI history.

---

## Features

* Fetch AQI using latitude & longitude
* Interactive map (drag to update AQI)
* Auto-detect user location
* Save locations (Slot A / B)
* View booking/history
* Reverse geocoding (location name from coordinates)
* Error handling and loading states

---

## Tech Stack

* SwiftUI – UI Development
* MVVM Architecture – Clean separation of concerns
* Alamofire – Networking
* CoreLocation – Location services
* Async/Await – Modern concurrency

---

## Setup Instructions

### 1. Add WAQI API Token

1. Open project in Xcode
2. Go to:
   Product → Scheme → Edit Scheme → Run → Arguments
3. Add Environment Variable:

```
WAQI_TOKEN = your_api_token_here
```

---

### 2. Location Permission

Ensure Info.plist contains:

```
NSLocationWhenInUseUsageDescription
```

Example:

```
We need your location to show AQI data.
```

---

## How to Run

1. Clone or download the project
2. Open in Xcode
3. Add your WAQI token
4. Run on simulator or real device

---

## App Flow

1. App launches
2. Location permission requested
3. User location fetched
4. Map updates to current location
5. AQI fetched and displayed
6. User can move map or save locations

---

## Assumptions

* AQI data is fetched from WAQI API
* Book/History API uses a mock endpoint (example.com)
* Location permission is required for full functionality

---

## Future Improvements

* Add caching for AQI data
* Retry mechanism for network failures
* Unit testing for ViewModel and API layer
* Better UI for permission handling
* Offline support

---

## Author

Gaurav Tiwari

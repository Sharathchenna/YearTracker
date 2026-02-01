//
//  LocationManager.swift
//  YearTracker
//
//  Created by Sharath Chenna on 01/02/26.
//

import Foundation
import CoreLocation
import Combine

/// Manages location tracking and gym geofencing
class LocationManager: NSObject, ObservableObject {
    static let shared = LocationManager()
    
    private let locationManager = CLLocationManager()
    private let geocoder = CLGeocoder()
    
    // MARK: - Published Properties
    @Published var isAtGym: Bool = false
    @Published var currentLocation: CLLocation?
    @Published var authorizationStatus: CLAuthorizationStatus = .notDetermined
    @Published var gymAddressString: String = ""
    
    // MARK: - Keys for SharedDefaults
    private let gymLatitudeKey = "yeartracker_gym_latitude"
    private let gymLongitudeKey = "yeartracker_gym_longitude"
    private let gymRadiusKey = "yeartracker_gym_radius"
    private let gymAddressKey = "yeartracker_gym_address"
    private let gymWarningEnabledKey = "yeartracker_gym_warning_enabled"
    private let warningDismissedUntilKey = "yeartracker_warning_dismissed_until"
    
    // MARK: - Gym Location Configuration
    var gymLocation: CLLocationCoordinate2D? {
        get {
            let lat = SharedDefaults.suite.double(forKey: gymLatitudeKey)
            let lon = SharedDefaults.suite.double(forKey: gymLongitudeKey)
            guard lat != 0 && lon != 0 else { return nil }
            return CLLocationCoordinate2D(latitude: lat, longitude: lon)
        }
        set {
            if let coord = newValue {
                SharedDefaults.suite.set(coord.latitude, forKey: gymLatitudeKey)
                SharedDefaults.suite.set(coord.longitude, forKey: gymLongitudeKey)
                reverseGeocodeGymLocation(coord)
            } else {
                SharedDefaults.suite.removeObject(forKey: gymLatitudeKey)
                SharedDefaults.suite.removeObject(forKey: gymLongitudeKey)
                SharedDefaults.suite.removeObject(forKey: gymAddressKey)
                gymAddressString = ""
            }
            checkIfAtGym()
        }
    }
    
    var isGymLocationSet: Bool {
        gymLocation != nil
    }
    
    /// Detection radius in meters (50m - 200m)
    var gymRadius: Double {
        get {
            let saved = SharedDefaults.suite.double(forKey: gymRadiusKey)
            return saved > 0 ? saved : 100 // Default 100m
        }
        set {
            SharedDefaults.suite.set(max(50, min(200, newValue)), forKey: gymRadiusKey)
            checkIfAtGym()
        }
    }
    
    /// Whether gym warning feature is enabled
    var isGymWarningEnabled: Bool {
        get {
            // Default to true if not set
            if SharedDefaults.suite.object(forKey: gymWarningEnabledKey) == nil {
                return true
            }
            return SharedDefaults.suite.bool(forKey: gymWarningEnabledKey)
        }
        set {
            SharedDefaults.suite.set(newValue, forKey: gymWarningEnabledKey)
        }
    }
    
    /// Whether warning is currently dismissed (with cooldown)
    var isWarningDismissed: Bool {
        if let dismissedUntil = SharedDefaults.suite.object(forKey: warningDismissedUntilKey) as? Date {
            return Date() < dismissedUntil
        }
        return false
    }
    
    /// Should we show the warning overlay?
    var shouldShowWarning: Bool {
        isGymWarningEnabled && isGymLocationSet && isAtGym && !isWarningDismissed
    }
    
    // MARK: - Initialization
    
    override init() {
        super.init()
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
        locationManager.distanceFilter = 10 // Update every 10 meters
        
        authorizationStatus = locationManager.authorizationStatus
        
        // Load saved gym address
        if let savedAddress = SharedDefaults.suite.string(forKey: gymAddressKey) {
            gymAddressString = savedAddress
        }
    }
    
    // MARK: - Public Methods
    
    func requestLocationPermission() {
        locationManager.requestWhenInUseAuthorization()
    }
    
    func startTracking() {
        guard authorizationStatus == .authorizedWhenInUse || authorizationStatus == .authorizedAlways else {
            requestLocationPermission()
            return
        }
        locationManager.startUpdatingLocation()
    }
    
    func stopTracking() {
        locationManager.stopUpdatingLocation()
    }
    
    func setGymToCurrentLocation() {
        guard let location = currentLocation else { return }
        gymLocation = location.coordinate
    }
    
    func clearGymLocation() {
        gymLocation = nil
        isAtGym = false
    }
    
    func dismissWarningTemporarily() {
        // Dismiss for 30 minutes
        let dismissUntil = Date().addingTimeInterval(30 * 60)
        SharedDefaults.suite.set(dismissUntil, forKey: warningDismissedUntilKey)
        objectWillChange.send()
    }
    
    func resetWarningDismissal() {
        SharedDefaults.suite.removeObject(forKey: warningDismissedUntilKey)
        objectWillChange.send()
    }
    
    // MARK: - Private Methods
    
    private func checkIfAtGym() {
        guard let gymCoord = gymLocation,
              let currentLoc = currentLocation else {
            isAtGym = false
            return
        }
        
        let gymLoc = CLLocation(latitude: gymCoord.latitude, longitude: gymCoord.longitude)
        let distance = currentLoc.distance(from: gymLoc)
        
        let wasAtGym = isAtGym
        isAtGym = distance <= gymRadius
        
        // Reset dismissal when entering gym (if previously left)
        if isAtGym && !wasAtGym {
            resetWarningDismissal()
        }
    }
    
    private func reverseGeocodeGymLocation(_ coordinate: CLLocationCoordinate2D) {
        let location = CLLocation(latitude: coordinate.latitude, longitude: coordinate.longitude)
        
        geocoder.reverseGeocodeLocation(location) { [weak self] placemarks, error in
            guard let self = self, let placemark = placemarks?.first else { return }
            
            var addressParts: [String] = []
            
            if let name = placemark.name {
                addressParts.append(name)
            }
            if let locality = placemark.locality {
                addressParts.append(locality)
            }
            
            let address = addressParts.joined(separator: ", ")
            
            DispatchQueue.main.async {
                self.gymAddressString = address
                SharedDefaults.suite.set(address, forKey: self.gymAddressKey)
            }
        }
    }
}

// MARK: - CLLocationManagerDelegate

extension LocationManager: CLLocationManagerDelegate {
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        currentLocation = location
        checkIfAtGym()
    }
    
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        print("Location error: \(error.localizedDescription)")
    }
    
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        authorizationStatus = manager.authorizationStatus
        
        switch authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways:
            startTracking()
        case .denied, .restricted:
            stopTracking()
        default:
            break
        }
    }
}

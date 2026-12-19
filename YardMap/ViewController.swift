//
//  ViewController.swift
//  YardMap
//
//  Created by Mitesh Patel on 6/20/25.
//



import UIKit
import CoreLocation
import MapKit

struct Measurement {
    var areaSqFt: Double
    var distanceFt: Double

    func summary() -> String {
        return String(format: "Area: %.2f sq ft, Distance: %.2f ft", areaSqFt, distanceFt)
    }
}

class ViewController: UIViewController, CLLocationManagerDelegate, MKMapViewDelegate {

    @IBOutlet weak var mapView: MKMapView!
    @IBOutlet weak var unitSegment: UISegmentedControl!

    let locationManager = CLLocationManager()

    var outerPoints: [CLLocationCoordinate2D] = []
    var innerPoints: [[CLLocationCoordinate2D]] = []
    var currentInnerPoints: [CLLocationCoordinate2D] = []

    var recordingOuter = false
    var recordingInner = false

    var lastMeasurement: Measurement?

    override func viewDidLoad() {
        super.viewDidLoad()
        locationManager.delegate = self
        locationManager.requestWhenInUseAuthorization()
        locationManager.startUpdatingLocation()
        mapView.showsUserLocation = true
        mapView.delegate = self
    }
    
    

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "showSummary",
           let summaryVC = segue.destination as? SummaryViewController,
           let measurement = lastMeasurement {

            let unit = selectedUnit()
            switch unit {
            case "meters":
                let sqm = measurement.areaSqFt / 10.7639
                let meters = measurement.distanceFt / 3.28084
                summaryVC.areaText = String(format: "Area: %.2f m²", sqm)
                summaryVC.distanceText = String(format: "Distance: %.2f m", meters)

            case "acres":
                let acres = measurement.areaSqFt / 43560.0
                let miles = measurement.distanceFt / 5280.0
                summaryVC.areaText = String(format: "Area: %.2f acres", acres)
                summaryVC.distanceText = String(format: "Distance: %.2f mi", miles)

            default:
                summaryVC.areaText = String(format: "Area: %.2f sq ft", measurement.areaSqFt)
                summaryVC.distanceText = String(format: "Distance: %.2f ft", measurement.distanceFt)
            }
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let coord = locations.last?.coordinate else { return }

        if recordingOuter {
            outerPoints.append(coord)
            if outerPoints.count > 1 {
                let segment = [outerPoints[outerPoints.count - 2], outerPoints.last!]
                drawLine(points: segment, color: .blue)
            }
        } else if recordingInner {
            currentInnerPoints.append(coord)
            if currentInnerPoints.count > 1 {
                let segment = [currentInnerPoints[currentInnerPoints.count - 2], currentInnerPoints.last!]
                drawLine(points: segment, color: .red)
            }
        }
    }

    
    func drawLine(points: [CLLocationCoordinate2D], color: UIColor) {
        let polyline = MKPolyline(coordinates: points, count: points.count)
        polyline.title = (color == .blue) ? "outer" : "inner"
        mapView.addOverlay(polyline)
    }

    
    func mapView(_ mapView: MKMapView, rendererFor overlay: MKOverlay) -> MKOverlayRenderer {
        if let polyline = overlay as? MKPolyline {
            let renderer = MKPolylineRenderer(polyline: polyline)
            if polyline.title == "outer" {
                renderer.strokeColor = .blue
            } else if polyline.title == "inner" {
                renderer.strokeColor = .red
            } else {
                renderer.strokeColor = .gray
            }
            renderer.lineWidth = 4.0
            return renderer
        }
        return MKOverlayRenderer(overlay: overlay)
    }


    @IBAction func startOuter(_ sender: UIButton) {
        outerPoints = []
        recordingOuter = true
        recordingInner = false
        print("Started recording outer...")
    }

    @IBAction func stopOuter(_ sender: UIButton) {
        recordingOuter = false
        print("Stopped recording outer.")
    }

    @IBAction func startInner(_ sender: UIButton) {
        currentInnerPoints = []
        recordingInner = true
        recordingOuter = false
        print("Started recording inner...")
    }

    @IBAction func stopInner(_ sender: UIButton) {
        recordingInner = false
        innerPoints.append(currentInnerPoints)
        print("Stopped recording inner.")
    }

    @IBAction func calculateAndGoToSummary(_ sender: UIButton) {
        guard outerPoints.count >= 3 else {
            print("Not enough points to calculate.")
            return
        }

        let outerArea = calculateArea(points: outerPoints)
        let innerArea = innerPoints.reduce(0.0) { $0 + calculateArea(points: $1) }
        let totalArea = outerArea - innerArea

        let totalDistance = calculateDistance(points: outerPoints) +
            innerPoints.reduce(0.0) { $0 + calculateDistance(points: $1) }

        lastMeasurement = Measurement(areaSqFt: totalArea, distanceFt: totalDistance)
        print("Calculated:", lastMeasurement!.summary())

        //performSegue(withIdentifier: "showSummary", sender: self)
    }

    func calculateArea(points: [CLLocationCoordinate2D]) -> Double {
        if points.count < 3 { return 0 }
        let mapPoints = points.map { MKMapPoint($0) }
        var area: Double = 0
        for i in 0..<mapPoints.count {
            let next = (i + 1) % mapPoints.count
            area += (mapPoints[i].x * mapPoints[next].y) - (mapPoints[next].x * mapPoints[i].y)
        }
        let meters = abs(area) * 0.5
        return meters * 10.7639
    }

    func calculateDistance(points: [CLLocationCoordinate2D]) -> Double {
        if points.count < 2 { return 0 }
        var total = 0.0
        for i in 0..<points.count - 1 {
            let p1 = CLLocation(latitude: points[i].latitude, longitude: points[i].longitude)
            let p2 = CLLocation(latitude: points[i+1].latitude, longitude: points[i+1].longitude)
            total += p1.distance(from: p2)
        }
        return total * 3.28084
    }

    func selectedUnit() -> String {
        switch unitSegment.selectedSegmentIndex {
        case 0: return "feet"
        case 1: return "meters"
        case 2: return "acres"
        default: return "feet"
        }
    }

    @IBAction func unitChanged(_ sender: UISegmentedControl) {
        print("Unit changed to: \(selectedUnit())")
    }

    @IBAction func reset(_ sender: UIButton) {
        outerPoints = []
        innerPoints = []
        currentInnerPoints = []
        mapView.removeOverlays(mapView.overlays)
        print("All data reset.")
    }
}


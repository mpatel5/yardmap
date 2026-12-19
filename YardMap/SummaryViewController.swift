//
//  SummaryViewController.swift
//  YardMap
//
//  Created by Mitesh Patel on 6/26/25.
//


import UIKit

class SummaryViewController: UIViewController {

    @IBOutlet weak var summaryAreaLabel: UILabel!
    @IBOutlet weak var summaryDistanceLabel: UILabel!

    var areaText: String?
    var distanceText: String?

    override func viewDidLoad() {
        super.viewDidLoad()

        summaryAreaLabel.text = areaText ?? "No area"
        summaryDistanceLabel.text = distanceText ?? "No distance"
    }
    


    
}

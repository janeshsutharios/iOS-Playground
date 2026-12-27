import UIKit

final class ViewController: UIViewController {
    private struct CodableModel: Decodable {
        let country: String
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        guard let url = Bundle.main.url(forResource: "demoJSONFile", withExtension: "json") else {
            print("Missing demoJSONFile.json")
            return
        }
        do {
            let data = try Data(contentsOf: url)
            let model = try JSONDecoder().decode(CodableModel.self, from: data)
            print(model.country)
        } catch {
            print("Could not read country:", error)
        }
    }
}

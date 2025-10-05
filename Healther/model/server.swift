import SwiftData

@Model
final class Server {
    var name: String
    var adress: String
    var ms: Int?
    var order: Int

    init(name: String, adress: String, ms: Int = 0, order: Int = 0) {
        self.name = name
        self.adress = adress
        self.ms = ms
        self.order = order
    }
}

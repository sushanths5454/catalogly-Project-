import Foundation

enum AppSecrets {

    private static let fallbackEnquiryEmail = "catloglenquiry@Catlogly.com"

    static var enquiryRecipientEmail: String {
        guard
            let url = Bundle.main.url(forResource: "Secrets", withExtension: "plist"),
            let data = try? Data(contentsOf: url),
            let object = try? PropertyListSerialization.propertyList(from: data, format: nil),
            let dict = object as? [String: Any],
            let email = dict["ENQUIRY_TO_EMAIL"] as? String,
            !email.isEmpty
        else {
            return fallbackEnquiryEmail
        }

        return email
    }
}

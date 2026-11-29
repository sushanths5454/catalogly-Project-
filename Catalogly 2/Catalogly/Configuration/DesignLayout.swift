import UIKit

enum DesignLayout {
    enum Theme {
        static let primary = UIColor.systemOrange
        static let primaryMuted = UIColor.systemOrange.withAlphaComponent(0.18)
        static let navTitle = primary
        static let ratingGreen = UIColor.systemGreen

        static let screenBackground = UIColor.systemBackground
        static let cardBackground = UIColor.secondarySystemBackground
        static let mutedBackground = UIColor.systemGray5
        static let clear = UIColor.clear
        static let onPrimary = UIColor.white
        static let secondaryText = UIColor.secondaryLabel
        static let primaryText = UIColor.label
        static let placeholderText = UIColor.placeholderText

        static let enquiryTagText = UIColor(red: 0.58, green: 0.35, blue: 0.17, alpha: 1)
        static let enquiryTagBackground = UIColor(red: 0.98, green: 0.90, blue: 0.85, alpha: 1)
    }

    enum Font {
        static func regular(_ size: CGFloat) -> UIFont { .systemFont(ofSize: size, weight: .regular) }
        static func medium(_ size: CGFloat) -> UIFont { .systemFont(ofSize: size, weight: .medium) }
        static func semibold(_ size: CGFloat) -> UIFont { .systemFont(ofSize: size, weight: .semibold) }
        static func bold(_ size: CGFloat) -> UIFont { .systemFont(ofSize: size, weight: .bold) }
    }

    enum Metric {
        static let xxs: CGFloat = 2
        static let xs: CGFloat = 4
        static let sm: CGFloat = 8
        static let md: CGFloat = 12
        static let lg: CGFloat = 16
        static let xl: CGFloat = 20

        static let searchFieldHeight: CGFloat = 48
        static let buttonIconSize: CGFloat = 32
        static let categoryHeaderHeight: CGFloat = 108
        static let defaultCornerRadius: CGFloat = 12
        static let cardCornerRadius: CGFloat = 12
        static let categoryIconSize: CGFloat = 56
        static let categoryIconRadius: CGFloat = 28
        static let productImageHeight: CGFloat = 210

        enum Enquiry {
            static let cardTop: CGFloat = 12
            static let cardHorizontalInset: CGFloat = 16
            static let cardHeight: CGFloat = 140

            static let imageLeading: CGFloat = 14
            static let imageSize: CGFloat = 112

            static let titleTop: CGFloat = 20
            static let titleSideInset: CGFloat = 14
            static let titleLines: Int = 2

            static let tagCornerRadius: CGFloat = 12
            static let tagLeadingFromPrice: CGFloat = 12
            static let tagHeight: CGFloat = 28
            static let tagTrailingInset: CGFloat = 14

            static let tableTop: CGFloat = 12

            static let submitTop: CGFloat = 10
            static let submitSideInset: CGFloat = 16
            static let submitHeight: CGFloat = 56
            static let submitCornerRadius: CGFloat = 14

            static let responseTop: CGFloat = 10
            static let responseBottom: CGFloat = 6

            static let textCellTitleTop: CGFloat = 8
            static let textCellSideInset: CGFloat = 16
            static let textCellFieldTop: CGFloat = 10
            static let textCellBottomInset: CGFloat = 8
            static let textCellCornerRadius: CGFloat = 14
            static let textCellTextInset: CGFloat = 14

            static let quantityTitleTop: CGFloat = 10
            static let quantitySubtitleTop: CGFloat = 2
            static let quantityTrailingInset: CGFloat = 16
            static let quantityStepperWidth: CGFloat = 190
            static let quantityStepperHeight: CGFloat = 72
            static let quantityStepperCornerRadius: CGFloat = 14
            static let quantityStepperSpacing: CGFloat = 14
            static let quantityStepperMarginsTopBottom: CGFloat = 10
            static let quantityStepperMarginsLeftRight: CGFloat = 12
            static let quantityLabelWidth: CGFloat = 26
            static let quantityButtonCornerRadius: CGFloat = 11
            static let quantityButtonWidth: CGFloat = 56
            static let quantityButtonHeight: CGFloat = 52

            static let messageTitleTop: CGFloat = 8
            static let messageSideInset: CGFloat = 16
            static let messageContainerTop: CGFloat = 10
            static let messageBottomInset: CGFloat = 8
            static let messageCornerRadius: CGFloat = 14
            static let messageTextInsetTopBottom: CGFloat = 10
            static let messageTextInsetLeftRight: CGFloat = 8

            static let rowDefaultHeight: CGFloat = 44
            static let rowTextFieldHeight: CGFloat = 94
            static let rowQuantityHeight: CGFloat = 108
            static let rowMessageHeight: CGFloat = 238
        }
    }

    enum Image {
        static var tabHome: UIImage? { UIImage(systemName: "house") }
        static var tabHomeSelected: UIImage? { UIImage(systemName: "house.fill") }
        static var tabCart: UIImage? { UIImage(systemName: "cart") }
        static var tabCartSelected: UIImage? { UIImage(systemName: "cart.fill") }
        static var tabProfile: UIImage? { UIImage(systemName: "person") }
        static var tabProfileSelected: UIImage? { UIImage(systemName: "person.fill") }
        static var search: UIImage? { UIImage(systemName: "magnifyingglass") }
        static var topCart: UIImage? { UIImage(systemName: "cart") }
        static var topCartSelected: UIImage? { UIImage(systemName: "cart.fill") }
    }

    enum Text {
        enum Common {
            static let ok = "OK"
            static let validation = "Validation"
            static let apiError = "API Error"
            static let cart = "Cart"
            static let home = "Home"
            static let profile = "Profile"
            static let enquiry = "Enquiry"
            static let searchProducts = "Search products"
        }

        enum Cart {
            static let empty = "Your cart is empty"
            static let added = "Added to cart"
            static let removed = "Removed from cart"
        }

        enum Enquiry {
            static let submit = "Submit Enquiry  >"
            static let responseSla = "We typically respond within 24 hours"
            static let fullNameRequired = "Please enter your full name."
            static let emailInvalid = "Please enter a valid email address."
            static let phoneInvalid = "Please enter a valid phone number."
            static let fullNameTitle = "Full Name"
            static let fullNamePlaceholder = "e.g. Alex Morgan"
            static let emailTitle = "Email Address"
            static let emailPlaceholder = "alex.morgan@example.com"
            static let phoneTitle = "Phone Number"
            static let phonePlaceholder = "+1 (555) 234-5678"
            static let quantityTitle = "Quantity"
            static let quantitySubtitle = "Units needed"
            static let messageTitle = "Message / Special Requirements"
            static let messagePlaceholder = "Tell us about delivery preferences, custom dimensions, or any questions..."
            static let subjectPrefix = "Enquiry for"
        }

        enum ProductDetail {
            static let title = "Lumina"
            static let color = "Color"
        }
    }

    static func applyNavigationBarTheme(_ navigationController: UINavigationController?) {
        navigationController?.navigationBar.tintColor = Theme.primary
        navigationController?.navigationBar.titleTextAttributes = [.foregroundColor: Theme.navTitle]
        navigationController?.navigationBar.largeTitleTextAttributes = [.foregroundColor: Theme.navTitle]
    }
}

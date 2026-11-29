//
//  HomeTabViewController.swift
//  Catalogly
//
//  Created by Sushanth Suvarna on 29/11/26.
//

import UIKit
import Combine

final class HomeTabViewController: UITabBarController {

    private let viewModel = HomeTabViewModel()
    private var cancellables = Set<AnyCancellable>()

    override func viewDidLoad() {
        super.viewDidLoad()
        setupTabs()
        bindViewModel()
        NotificationCenter.default.addObserver(self, selector: #selector(updateCartBadge), name: .cartDidChange, object: nil)
        updateCartBadge()
        viewModel.makeAPICall()
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    private func setupTabs() {
        let homeVC = HomeViewController(viewModel: viewModel)
        let cartVC = CartViewController()
        let profileVC = ProfileViewController()

        homeVC.tabBarItem = UITabBarItem(
            title: DesignLayout.Text.Common.home,
            image: DesignLayout.Image.tabHome,
            selectedImage: DesignLayout.Image.tabHomeSelected
        )
        cartVC.tabBarItem = UITabBarItem(
            title: DesignLayout.Text.Common.cart,
            image: DesignLayout.Image.tabCart,
            selectedImage: DesignLayout.Image.tabCartSelected
        )
        profileVC.tabBarItem = UITabBarItem(
            title: DesignLayout.Text.Common.profile,
            image: DesignLayout.Image.tabProfile,
            selectedImage: DesignLayout.Image.tabProfileSelected
        )

        tabBar.tintColor = DesignLayout.Theme.primary
        viewControllers = [homeVC, cartVC, profileVC].map { root in
            let navController = UINavigationController(rootViewController: root)
            DesignLayout.applyNavigationBarTheme(navController)
            return navController
        }
    }

    private func bindViewModel() {
        viewModel.$products
            .sink { [weak self] items in
                self?.viewControllers?.first?.tabBarItem.badgeValue = items.isEmpty ? nil : "\(items.count)"
            }
            .store(in: &cancellables)

        viewModel.$errorMessage
            .compactMap { $0 }
            .sink { [weak self] message in
                let alert = UIAlertController(title: DesignLayout.Text.Common.apiError, message: message, preferredStyle: .alert)
                alert.addAction(UIAlertAction(title: DesignLayout.Text.Common.ok, style: .default))
                self?.present(alert, animated: true)
            }
            .store(in: &cancellables)
    }

    @objc private func updateCartBadge() {
        let count = CartStore.shared.cartCount()
        viewControllers?[1].tabBarItem.badgeValue = count == 0 ? nil : "\(count)"
    }
}

import SwiftUI

// MARK: - WhatsNew

/// A WhatsNew object
public struct WhatsNew {
    
    // MARK: Properties
    
    /// The Version
    public var version: Version
    
    /// The Title
    public var title: Title

    /// Optional app icon artwork displayed above the title.
    public var appIcon: Image?

    /// The sheet background color. A `nil` value uses the system background.
    public var sheetBackgroundColor: Color?
    
    /// The Features
    public var features: [Feature]
    
    /// The PrimaryAction
    public var primaryAction: PrimaryAction
    
    /// The optional SecondaryAction
    public var secondaryAction: SecondaryAction?
    
    // MARK: Initializer
    
    /// Creates a new instance of `WhatsNew`
    /// - Parameters:
    ///   - version: The Version. Default value `.current()`
    ///   - title: The Title
    ///   - features: The Features
    ///   - primaryAction: The PrimaryAction. Default value `.init()`
    ///   - secondaryAction: The optional SecondaryAction. Default value `nil`
    public init(
        version: Version = .current(),
        title: Title,
        features: [Feature],
        primaryAction: PrimaryAction = .init(),
        secondaryAction: SecondaryAction? = nil
    ) {
        self.init(
            version: version,
            title: title,
            appIcon: nil,
            features: features,
            primaryAction: primaryAction,
            secondaryAction: secondaryAction
        )
    }

    /// Creates release notes with an optional app icon above the title.
    public init(
        version: Version = .current(),
        title: Title,
        appIcon: Image?,
        features: [Feature],
        primaryAction: PrimaryAction = .init(),
        secondaryAction: SecondaryAction? = nil
    ) {
        self.init(
            version: version,
            title: title,
            appIcon: appIcon,
            sheetBackgroundColor: nil,
            features: features,
            primaryAction: primaryAction,
            secondaryAction: secondaryAction
        )
    }

    /// Creates release notes with a custom sheet background color and optional app icon.
    public init(
        version: Version = .current(),
        title: Title,
        appIcon: Image? = nil,
        sheetBackgroundColor: Color?,
        features: [Feature],
        primaryAction: PrimaryAction = .init(),
        secondaryAction: SecondaryAction? = nil
    ) {
        self.version = version
        self.title = title
        self.appIcon = appIcon
        self.sheetBackgroundColor = sheetBackgroundColor
        self.features = features
        self.primaryAction = primaryAction
        self.secondaryAction = secondaryAction
    }
    
}

// MARK: - Identifiable

extension WhatsNew: Identifiable {
    
    /// The stable identity of the entity associated with this instance.
    public var id: Version {
        self.version
    }
    
}

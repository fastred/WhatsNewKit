import SwiftUI

// MARK: - WhatsNewView

/// A WhatsNewView
public struct WhatsNewView {
    
    // MARK: Properties
    
    /// The WhatsNew object
    private let whatsNew: WhatsNew
    
    /// The WhatsNewVersionStore
    private let whatsNewVersionStore: WhatsNewVersionStore?
    
    /// The WhatsNew Layout
    private let layout: WhatsNew.Layout

    private let usesSheetToolbar: Bool

    #if os(iOS)
    @Environment(\.verticalSizeClass) private var verticalSizeClass
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    #endif
    
    /// The View that is presented by the SecondaryAction
    @State
    private var secondaryActionPresentedView: WhatsNew.SecondaryAction.Action.PresentedView?
    
    /// The PresentationMode
    @Environment(\.presentationMode)
    private var presentationMode
    
    // MARK: Initializer
    
    /// Creates a new instance of `WhatsNewView`
    /// - Parameters:
    ///   - whatsNew: The WhatsNew object
    ///   - versionStore: The optional WhatsNewVersionStore. Default value `nil`
    ///   - layout: The WhatsNew Layout. Default value `.default`
    public init(
        whatsNew: WhatsNew,
        versionStore: WhatsNewVersionStore? = nil,
        layout: WhatsNew.Layout = .default
    ) {
        self.init(
            whatsNew: whatsNew,
            versionStore: versionStore,
            layout: layout,
            usesSheetToolbar: false
        )
    }

    init(
        whatsNew: WhatsNew,
        versionStore: WhatsNewVersionStore?,
        layout: WhatsNew.Layout,
        usesSheetToolbar: Bool
    ) {
        self.whatsNew = whatsNew
        self.whatsNewVersionStore = versionStore
        self.layout = layout
        self.usesSheetToolbar = usesSheetToolbar
    }
    
}

// MARK: - View

extension WhatsNewView: View {
    
    /// The content and behavior of the view.
    public var body: some View {
        self.presentationWithBackground
        .sheet(
            item: self.$secondaryActionPresentedView,
            content: { $0.view }
        )
        .onDisappear {
            // Save presented WhatsNew Version, if available
            self.whatsNewVersionStore?.save(
                presentedVersion: self.whatsNew.version
            )
        }
    }
    
}

// MARK: - ContentView

private extension WhatsNewView {

    @ViewBuilder
    var presentationWithBackground: some View {
        if let color = self.whatsNew.sheetBackgroundColor,
           self.usesSheetToolbar,
           #available(macOS 13.3, *) {
            self.presentationContent.presentationBackground(color)
        } else {
            self.presentationContent.background {
                self.whatsNew.sheetBackgroundColor?.ignoresSafeArea()
            }
        }
    }

    @ViewBuilder
    var presentationContent: some View {
        #if os(iOS)
        if self.usesSheetToolbar {
            NavigationStack {
                self.contentView
                    .toolbarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .topBarTrailing) {
                            self.closeButton
                        }
                    }
            }
        } else {
            self.contentView.safeAreaBar(edge: .top, alignment: .trailing, spacing: 0) {
                self.closeButton
                    .buttonStyle(.glass)
                    .buttonBorderShape(.circle)
                    .controlSize(.large)
                    .padding(.vertical, 4)
                    .padding(.horizontal, 20)
            }
        }
        #else
        self.contentView.overlay(alignment: .topTrailing) {
            self.closeButton
                .padding(.top, 16)
                .padding(.trailing, 20)
        }
        #endif
    }

    /// The close button that performs the primary dismiss action.
    var closeButton: some View {
        #if os(iOS)
        Button(role: .close, action: self.performPrimaryDismissAction) {
            Image(systemName: "xmark")
        }
        .accessibilityLabel("Close")
        #else
        Button(
            action: self.performPrimaryDismissAction
        ) {
            Image(systemName: "xmark")
                .font(.headline.weight(.semibold))
                .foregroundColor(.secondary)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Close")
        #endif
    }
    
    /// The WhatsNew content view with platform-specific footer presentation.
    @ViewBuilder
    var contentView: some View {
        #if os(iOS)
        let inlineActions = self.verticalSizeClass == .compact || self.dynamicTypeSize.isAccessibilitySize
        self.scrollView(inlineActions: inlineActions)
            .safeAreaBar(edge: .bottom, spacing: 0) {
                if !inlineActions {
                    self.footerWithPadding
                }
            }
        #else
        ZStack {
            self.scrollView()
            VStack {
                Spacer()
                self.footerWithPadding
            }
            .edgesIgnoringSafeArea(.bottom)
        }
        #endif
    }
    
    /// The content ScrollView.
    func scrollView(inlineActions: Bool = false) -> some View {
        ScrollView(
            .vertical,
            showsIndicators: self.layout.showsScrollViewIndicators
        ) {
            // Content Stack
            VStack(
                spacing: self.layout.contentSpacing
            ) {
                self.header
                // Feature List
                VStack(
                    alignment: .leading,
                    spacing: self.layout.featureListSpacing
                ) {
                    // Feature
                    ForEach(
                        self.whatsNew.features,
                        id: \.self,
                        content: self.feature
                    )
                }
                .modifier(FeaturesPadding())
                .padding(self.layout.featureListPadding)
            }
            .padding(.horizontal)
            .padding(self.layout.contentPadding)
            // ScrollView bottom content inset
            Color.clear
                .padding(
                    .bottom,
                    self.layout.scrollViewBottomContentInset
                )
            if inlineActions {
                self.footerWithPadding
            }
        }
        #if os(iOS)
        .scrollBounceBehavior(.basedOnSize, axes: .vertical)
        #endif
    }
    
    /// The footer with the configured padding modifier.
    var footerWithPadding: some View {
        self.footer
            .modifier(FooterPadding())
    }
    
    func performPrimaryDismissAction() {
        // Invoke HapticFeedback, if available
        self.whatsNew.primaryAction.hapticFeedback?()
        // Dismiss
        self.presentationMode.wrappedValue.dismiss()
        // Invoke on dismiss, if available
        self.whatsNew.primaryAction.onDismiss?()
    }
}

// MARK: - Title

private extension WhatsNewView {

    var header: some View {
        VStack(spacing: 36) {
            if let appIcon = self.whatsNew.appIcon {
                appIcon
                    .resizable()
                    .scaledToFit()
                    .frame(width: 80, height: 80)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .accessibilityHidden(true)
            }
            self.title
        }
    }

    var usesIOSDesign: Bool {
        #if os(iOS)
        true
        #else
        false
        #endif
    }

    /// The Title View
    @ViewBuilder
    var title: some View {
        let text = Text(
            whatsNewText: self.whatsNew.title.text
        )
            .fixedSize(horizontal: false, vertical: true)

        if self.usesIOSDesign {
            text
                .font(.title2.bold())
                .multilineTextAlignment(.leading)
                .accessibilityAddTraits(.isHeader)
                .frame(maxWidth: .infinity, alignment: .leading)
                .modifier(FeaturesPadding())
                .padding(.leading, self.layout.featureListPadding.leading)
                .padding(.trailing, self.layout.featureListPadding.trailing)
        } else {
            text
                .font(.largeTitle.bold())
                .multilineTextAlignment(.center)
        }
    }
    
}

// MARK: - Feature

private extension WhatsNewView {
    
    /// The Feature View
    /// - Parameter feature: A WhatsNew Feature
    func feature(
        _ feature: WhatsNew.Feature
    ) -> some View {
        HStack(
            alignment: self.layout.featureHorizontalAlignment,
            spacing: self.layout.featureHorizontalSpacing
        ) {
            feature
                .image
                .view()
                .frame(width: self.layout.featureImageWidth)
            VStack(
                alignment: .leading,
                spacing: self.layout.featureVerticalSpacing
            ) {
                Text(
                    whatsNewText: feature.title
                )
                .font(self.usesIOSDesign ? .headline : .subheadline.weight(.semibold))
                .foregroundColor(.primary)
                .fixedSize(horizontal: false, vertical: true)
                Text(
                    whatsNewText: feature.subtitle
                )
                .font(self.usesIOSDesign ? .body : .subheadline)
                .foregroundColor(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            }
            .multilineTextAlignment(.leading)
        }.accessibilityElement(children: .combine)
    }
    
}

// MARK: - Footer

private extension WhatsNewView {
    
    /// The Footer View
    var footer: some View {
        VStack(
            spacing: self.layout.footerActionSpacing
        ) {
            // Check if a secondary action is available
            if let secondaryAction = self.whatsNew.secondaryAction {
                // Secondary Action Button
                Button(
                    action: {
                        // Invoke HapticFeedback, if available
                        secondaryAction.hapticFeedback?()
                        // Switch on Action
                        switch secondaryAction.action {
                        case .present(let view):
                            // Set secondary action presented view
                            self.secondaryActionPresentedView = .init(view: view)
                        case .custom(let action):
                            // Invoke action with PresentationMode
                            action(self.presentationMode)
                        }
                    }
                ) {
                    Text(
                        whatsNewText: secondaryAction.title
                    )
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: self.usesIOSDesign)
                    .frame(minHeight: self.usesIOSDesign ? 44 : nil)
                    .contentShape(Rectangle())
                }
                #if os(macOS)
                .buttonStyle(
                    PlainButtonStyle()
                )
                #endif
                .foregroundColor(secondaryAction.foregroundColor)
            }
            self.primaryButton
        }
    }

    @ViewBuilder
    var primaryButton: some View {
        #if os(iOS)
        let action = self.whatsNew.primaryAction
        let button = Button(action: self.performPrimaryDismissAction) {
            Text(whatsNewText: action.title)
                .font(.headline)
                .foregroundColor(action.foregroundColor == .white ? nil : action.foregroundColor)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(.glassProminent)
        .controlSize(.large)

        if action.backgroundColor == .accentColor {
            button
        } else {
            button.tint(action.backgroundColor)
        }
        #else
        Button(action: self.performPrimaryDismissAction) {
            Text(whatsNewText: self.whatsNew.primaryAction.title)
        }
        .buttonStyle(PrimaryButtonStyle(primaryAction: self.whatsNew.primaryAction, layout: self.layout))
        #if os(macOS)
        .keyboardShortcut(.defaultAction)
        #endif
        #endif
    }
    
}

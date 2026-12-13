import Card_iOS
@objc(CardSdkReactNativeViewManager)
class CardSdkReactNativeViewManager: RCTViewManager {
    
    override func view() -> (CardSdkReactNativeView) {
        return CardSdkReactNativeView()
    }
    
    @objc override static func requiresMainQueueSetup() -> Bool {
        return false
    }
    
    @objc func generateToken(_ node:NSNumber) {
      DispatchQueue.main.async {
        // A stale tag, or one of another view type, is ignored instead of crashing the app.
        guard let cardView = self.bridge.uiManager.view(forReactTag: node) as? CardSdkReactNativeView else { return }
        cardView.generateToken()
      }
    }
    
}

class CardSdkReactNativeView : UIView {
    
    var tapCardView: TapCardView!
    let controller = RCTPresentedViewController()
    
    @objc var onReadyCallback: RCTDirectEventBlock?
    @objc var onFocusCallback: RCTDirectEventBlock?
    @objc var onBinIdentification: RCTDirectEventBlock?
    @objc var onInvalidInput: RCTDirectEventBlock?
    @objc var onSuccess: RCTDirectEventBlock?
    @objc var onError: RCTDirectEventBlock?
    @objc var onHeightChange: RCTDirectEventBlock?
    @objc var onChangeSaveCard: RCTDirectEventBlock?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        commonInit()
    }
    
    //MARK: - Private methods
    /// Used as a consolidated method to do all the needed steps upon creating the view
    private func commonInit() {
        tapCardView = TapCardView()
        self.addSubview(tapCardView)
        setupConstraints()
    }
    
    private func setupConstraints() {
        // Defensive coding
        guard let tapCardView = self.tapCardView else {
            return
        }
        
        // Preprocessing needed setup
        tapCardView.translatesAutoresizingMaskIntoConstraints = false
        
        // Define the web view constraints
        let top  = tapCardView.topAnchor.constraint(equalTo: self.topAnchor)
        let left = tapCardView.leftAnchor.constraint(equalTo: self.leftAnchor)
        let right = tapCardView.rightAnchor.constraint(equalTo: self.rightAnchor)
        let bottom = tapCardView.bottomAnchor.constraint(equalTo: self.bottomAnchor)
        NSLayoutConstraint.activate([left, right, top, bottom])
        
    }
    
    @objc var color: String = "" {
        didSet {
            self.backgroundColor = .clear
        }
    }
    
    @objc func generateToken() {
        tapCardView.generateTapToken()
    }
    
    
    
    
    @objc var config: [String:Any] = [:] {
        didSet {
            startCardSDK()
        }
    }
    
    /// Stops the payer from copying or cutting text out of the card fields. On by default.
    @objc var disableCopyAndCut: Bool = true {
        didSet {
            // Card-iOS applies it from the next load of the card form, so a started form loads again.
            if disableCopyAndCut != oldValue && !config.isEmpty {
                startCardSDK()
            }
        }
    }
    
    private var startScheduled = false
    
    /// Starts (or restarts) the card form once React has set all the props of this update, so
    /// config and disableCopyAndCut can come in any order and still lead to one load.
    private func startCardSDK() {
        guard !startScheduled else { return }
        startScheduled = true
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            self.startScheduled = false
            self.tapCardView.applyCopyAndCutSetting(self.disableCopyAndCut)
            self.tapCardView.initTapCardSDK(configDict: self.config, delegate: self, presentScannerIn: self.controller)
        }
    }
}

extension TapCardView {
    /// Sets Card-iOS's disableCopyAndCut. Card-iOS has it from 1.0.11; CocoaPods installs 1.0.10 when
    /// the app's Podfile doesn't list Tap's spec repo, so it is set by name and left out there.
    func applyCopyAndCutSetting(_ disableCopyAndCut: Bool) {
        guard responds(to: NSSelectorFromString("setDisableCopyAndCut:")) else { return }
        setValue(disableCopyAndCut, forKey: "disableCopyAndCut")
    }
}


extension CardSdkReactNativeView: TapCardViewDelegate {
    func onSuccess(data: String) {
        guard let onSuccess = onSuccess else{
            return
        }
        onSuccess(["data": data])
    }
    
   
    func onReady() {
        guard let onReadyCallback = onReadyCallback else{
            return
        }
        onReadyCallback([:])
    }
    func onFocus() {
        guard let onFocusCallback = onFocusCallback else{
            return
        }
        onFocusCallback([:])
    }
    func onBinIdentification(data: String) {
        guard let onBinIdentification = onBinIdentification else{
            return
        }
        onBinIdentification(["data": data])
    }
    func onInvalidInput(invalid: Bool) {
        guard let onInvalidInput = onInvalidInput else{
            return
        }
        onInvalidInput(["data": invalid])
    }
    func onError(data: String) {
        guard let onError = onError else{
            return
        }
        onError(["data": data])
    }
    func onHeightChange(height: Double) {
        guard let onHeightChange = onHeightChange else{
            return
        }
        onHeightChange(["data": height])
    }
  
  func onChangeSaveCard(enabled: Bool) {
    guard let onChangeSaveCard = onChangeSaveCard else{
        return
    }
    onChangeSaveCard(["data": enabled])
  }
}

import Foundation
import StoreKit

/// 独立的 StoreKit 1 内购库，对应「内购流程.drawio」的第一页。
/// 首次访问 shared 才注册交易观察者；当前没有接入 AppDelegate 或 Flutter 桥接。
/// 外部在主线程设置回调；所有回调均在主线程执行。
/// 只有一组回调，不负责 orderCode 归属、SDK 验单、发货或 Loading/Toast。
final class SomiePurchaseManager: NSObject {
  static let shared = SomiePurchaseManager()

  /// The first decoded byte is the per-string XOR key.
  private static func text(_ encoded: String) -> String {
    guard let data = Data(base64Encoded: encoded), let key = data.first else {
      return String()
    }
    return String(decoding: data.dropFirst().map { $0 ^ key }, as: UTF8.self)
  }

  enum FailureCode: RawRepresentable, Hashable {
    case paymentsDisabled
    case productRequestFailed
    case productUnavailable
    case purchaseCancelled
    case purchaseFailed
    case missingTransactionID
    case missingReceipt

    var rawValue: String {
      switch self {
      case .paymentsDisabled:
        return SomiePurchaseManager.text("RRUkPCggKzE2ASw2JCcpICE=")
      case .productRequestFailed:
        return SomiePurchaseManager.text("6rqYhY6fiZ64j5ufj5merIuDho+O")
      case .productUnavailable:
        return SomiePurchaseManager.text("/a2PkpmInomok5yLnJSRnJ+RmA==")
      case .purchaseCancelled:
        return SomiePurchaseManager.text("mcns6/rx+Or82vj3+vz19fz9")
      case .purchaseFailed:
        return SomiePurchaseManager.text("WwsuKTgzOig+HToyNz4/")
      case .missingTransactionID:
        return SomiePurchaseManager.text("66aCmJiChYy/mYqFmIqIn4KEhaKv")
      case .missingReceipt:
        return SomiePurchaseManager.text("3ZC0rq60s7qPuL64tK2p")
      }
    }

    init?(rawValue: String) {
      let codes: [Self] = [
        .paymentsDisabled, .productRequestFailed, .productUnavailable,
        .purchaseCancelled, .purchaseFailed, .missingTransactionID, .missingReceipt,
      ]
      guard let code = codes.first(where: { $0.rawValue == rawValue }) else { return nil }
      self = code
    }

    var message: String {
      switch self {
      case .paymentsDisabled:
        return SomiePurchaseManager.text("czodXjIDA1MjBgEQGxIAFgBTEgEWUxcaABIRHxYXUxwdUwcbGgBTFxYFGhAWXQ==")
      case .productRequestFailed:
        return SomiePurchaseManager.text("iN3m6erk7aj856j67fn97fv8qPzg7aj4+ufs/ev8pg==")
      case .productUnavailable:
        return SomiePurchaseManager.text("L3tHSg9dSl5aSlxbSksPX11AS1pMWw9GXA9aQU5ZTkZDTk1DSgE=")
      case .purchaseCancelled:
        return SomiePurchaseManager.text("77uHis+fmp2Mh46cis+YjpzPjI6BjIqDg4qLwQ==")
      case .purchaseFailed:
        return SomiePurchaseManager.text("tuLe05bGw8TV3tfF05bQ19/a09KY")
      case .missingTransactionID:
        return SomiePurchaseManager.text("VAA8MXQkISY3PDUnMXQ8NSd0Ojt0ICY1Oic1NyA9Ozp0PTAxOiA9Mj0xJno=")
      case .missingReceipt:
        return SomiePurchaseManager.text("ofXJxIHg0dGB8tXO08SB08TCxMjR1YHI0oHUz8DXwMjNwMPNxI8=")
      }
    }
  }

  struct Failure: LocalizedError {
    let productID: String
    let code: FailureCode
    let underlyingError: Error?

    var isCancelled: Bool { code == .purchaseCancelled }
    var errorDescription: String? {
      underlyingError?.localizedDescription ?? code.message
    }
  }

  struct PurchaseResult {
    let productID: String
    let transactionID: String
    let receiptBase64: String
  }

  var onStart: ((String) -> Void)?
  var onFailure: ((Failure) -> Void)?
  var onSuccess: ((PurchaseResult) -> Void)?

  private final class ProductRequestContext {
    let request: SKProductsRequest
    let productID: String
    let retryCount: Int
    var timeout: DispatchWorkItem?

    init(request: SKProductsRequest, productID: String, retryCount: Int) {
      self.request = request
      self.productID = productID
      self.retryCount = retryCount
    }
  }

  private struct ReceiptRequestContext {
    // SKRequest.delegate 是弱引用，必须持有请求直到完成。
    let request: SKReceiptRefreshRequest
    let productID: String
    let transactionID: String
  }

  private let productRequestTimeout: TimeInterval = 15
  private var productRequests: [ObjectIdentifier: ProductRequestContext] = [:]
  private var receiptRequests: [ObjectIdentifier: ReceiptRequestContext] = [:]

  private override init() {
    super.init()
    onMain {
      SKPaymentQueue.default().add(self)
    }
  }

  /// 每次调用直接开始本次商品请求，不等待 SDK 的上一笔验单。
  func purchase(productID: String) {
    onMain {
      guard SKPaymentQueue.canMakePayments() else {
        self.fail(.paymentsDisabled, productID: productID)
        return
      }
      self.onStart?(productID)
      self.requestProduct(productID: productID, retryCount: 0)
    }
  }

  private func requestProduct(productID: String, retryCount: Int) {
    let request = SKProductsRequest(productIdentifiers: [productID])
    let context = ProductRequestContext(
      request: request,
      productID: productID,
      retryCount: retryCount
    )
    productRequests[ObjectIdentifier(request)] = context
    request.delegate = self

    let timeout = DispatchWorkItem { [weak self, weak request] in
      guard let self, let request,
            let expired = self.takeProductRequest(request, cancel: true)
      else {
        return
      }

      if expired.retryCount == 0 {
        self.requestProduct(productID: expired.productID, retryCount: 1)
      } else {
        self.fail(
          .productRequestFailed,
          productID: expired.productID,
          error: NSError(
            domain: NSURLErrorDomain,
            code: NSURLErrorTimedOut,
            userInfo: [NSLocalizedDescriptionKey: SomiePurchaseManager.text("Sx8jLms7OSQvPig/azkuOj4uOD9rPyImLi9rJD4/ZQ==")]
          )
        )
      }
    }
    context.timeout = timeout
    DispatchQueue.main.asyncAfter(
      deadline: .now() + productRequestTimeout,
      execute: timeout
    )
    request.start()
  }

  private func takeProductRequest(
    _ request: SKRequest,
    cancel: Bool = false
  ) -> ProductRequestContext? {
    guard let context = productRequests.removeValue(forKey: ObjectIdentifier(request)) else {
      return nil
    }
    context.timeout?.cancel()
    context.request.delegate = nil
    if cancel {
      context.request.cancel()
    }
    return context
  }

  private func completePurchase(_ transaction: SKPaymentTransaction, queue: SKPaymentQueue) {
    let productID = transaction.payment.productIdentifier
    let transactionID = transaction.transactionIdentifier

    // 按流程图先结束苹果交易，再取得收据；后续验单交给项目接入层。
    queue.finishTransaction(transaction)
    guard let transactionID, !transactionID.isEmpty else {
      fail(.missingTransactionID, productID: productID)
      return
    }

    if let receipt = readReceipt() {
      succeed(productID: productID, transactionID: transactionID, receipt: receipt)
      return
    }

    // 每笔成功交易最多刷新一次，不递归重试刷新。
    let request = SKReceiptRefreshRequest()
    receiptRequests[ObjectIdentifier(request)] = ReceiptRequestContext(
      request: request,
      productID: productID,
      transactionID: transactionID
    )
    request.delegate = self
    request.start()
  }

  private func readReceipt() -> Data? {
    guard let url = Bundle.main.appStoreReceiptURL,
          let receipt = try? Data(contentsOf: url),
          !receipt.isEmpty
    else {
      return nil
    }
    return receipt
  }

  private func succeed(productID: String, transactionID: String, receipt: Data) {
    onSuccess?(PurchaseResult(
      productID: productID,
      transactionID: transactionID,
      receiptBase64: receipt.base64EncodedString(options: [])
    ))
  }

  private func fail(_ code: FailureCode, productID: String, error: Error? = nil) {
    onFailure?(Failure(productID: productID, code: code, underlyingError: error))
  }

  private func onMain(_ action: @escaping () -> Void) {
    if Thread.isMainThread {
      action()
    } else {
      DispatchQueue.main.async(execute: action)
    }
  }
}

extension SomiePurchaseManager: SKProductsRequestDelegate {
  func productsRequest(_ request: SKProductsRequest, didReceive response: SKProductsResponse) {
    onMain {
      // 已超时或被取消的旧请求不会继续触发支付。
      guard let context = self.takeProductRequest(request) else {
        return
      }
      guard let product = response.products.first(where: {
        $0.productIdentifier == context.productID
      }) else {
        self.fail(.productUnavailable, productID: context.productID)
        return
      }

      SKPaymentQueue.default().add(SKPayment(product: product))
    }
  }

  func request(_ request: SKRequest, didFailWithError error: Error) {
    onMain {
      if let context = self.takeProductRequest(request) {
        // 普通请求失败直接返回；只有超时才重试一次。
        self.fail(.productRequestFailed, productID: context.productID, error: error)
      } else if let context = self.receiptRequests.removeValue(
        forKey: ObjectIdentifier(request)
      ) {
        context.request.delegate = nil
        self.fail(.missingReceipt, productID: context.productID, error: error)
      }
    }
  }

  func requestDidFinish(_ request: SKRequest) {
    onMain {
      guard let context = self.receiptRequests.removeValue(forKey: ObjectIdentifier(request)) else {
        return
      }
      context.request.delegate = nil
      guard let receipt = self.readReceipt() else {
        self.fail(.missingReceipt, productID: context.productID)
        return
      }
      self.succeed(
        productID: context.productID,
        transactionID: context.transactionID,
        receipt: receipt
      )
    }
  }
}

extension SomiePurchaseManager: SKPaymentTransactionObserver {
  func paymentQueue(_ queue: SKPaymentQueue, updatedTransactions transactions: [SKPaymentTransaction]) {
    onMain {
      for transaction in transactions {
        switch transaction.transactionState {
        case .purchased:
          self.completePurchase(transaction, queue: queue)
        case .failed:
          let productID = transaction.payment.productIdentifier
          let error = transaction.error as NSError?
          queue.finishTransaction(transaction)
          let cancelled = error?.domain == SKErrorDomain &&
            error?.code == SKError.paymentCancelled.rawValue
          self.fail(
            cancelled ? .purchaseCancelled : .purchaseFailed,
            productID: productID,
            error: error
          )
        case .purchasing, .deferred, .restored:
          // 按流程图不处理这些状态，也不产生成功/失败回调。
          break
        @unknown default:
          break
        }
      }
    }
  }
}

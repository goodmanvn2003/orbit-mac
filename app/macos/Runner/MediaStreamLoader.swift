import AVFoundation
import UniformTypeIdentifiers

/// Feeds AVFoundation from Orbit's loopback stream server.
///
/// AVFoundation never sees the HTTP address. Given one, it would keep its own
/// web storage on disk. An ephemeral session keeps the decrypted bytes in memory.
final class MediaStreamLoader: NSObject, AVAssetResourceLoaderDelegate, URLSessionDataDelegate {
  private static let loopbackHosts: Set<String> = ["127.0.0.1", "localhost", "::1", "[::1]"]

  /// Bytes one request may deliver at full speed, and the rate after that.
  /// AVFoundation accepts data faster than it plays it, so without a limit a
  /// large file would be decrypted into memory as fast as the disk allows.
  private static let burstBytes = 32 * 1024 * 1024
  private static let bytesPerSecond = 48.0 * 1024 * 1024

  private final class Transfer {
    init(_ request: AVAssetResourceLoadingRequest, _ task: URLSessionDataTask) {
      self.request = request
      self.task = task
    }
    let request: AVAssetResourceLoadingRequest
    let task: URLSessionDataTask
    let started = Date()
    var delivered = 0
  }

  private let source: URL
  private let queue = DispatchQueue(label: "orbit.media-stream")
  private var session: URLSession!
  private var transfers: [Int: Transfer] = [:]

  static func validate(_ raw: Any?) -> URL? {
    guard let raw = raw as? String, raw.utf8.count <= 2048,
      !raw.unicodeScalars.contains(where: { $0.value <= 0x20 || $0.value == 0x7f }),
      let url = URL(string: raw), url.scheme?.lowercased() == "http",
      url.user == nil, url.password == nil,
      let host = url.host?.lowercased(), loopbackHosts.contains(host)
    else { return nil }
    return url
  }

  init(source: URL) {
    self.source = source
    super.init()
    let configuration = URLSessionConfiguration.ephemeral
    configuration.urlCache = nil
    configuration.httpCookieStorage = nil
    configuration.requestCachePolicy = .reloadIgnoringLocalAndRemoteCacheData
    // The first bytes can wait for a download from Telegram.
    configuration.timeoutIntervalForRequest = 120
    // A proxy must never see the stream address.
    configuration.connectionProxyDictionary = [:]
    let delegateQueue = OperationQueue()
    delegateQueue.underlyingQueue = queue
    delegateQueue.maxConcurrentOperationCount = 1
    session = URLSession(
      configuration: configuration, delegate: self, delegateQueue: delegateQueue)
  }

  func makeAsset() -> AVURLAsset {
    let asset = AVURLAsset(url: URL(string: "orbit-stream://media")!)
    asset.resourceLoader.setDelegate(self, queue: queue)
    return asset
  }

  /// Ends every request. The session keeps this object alive until then.
  func stop() {
    queue.async {
      for transfer in self.transfers.values {
        transfer.request.finishLoading(with: URLError(.cancelled))
      }
      self.transfers.removeAll()
      self.session.invalidateAndCancel()
    }
  }

  // MARK: AVAssetResourceLoaderDelegate

  func resourceLoader(
    _ resourceLoader: AVAssetResourceLoader,
    shouldWaitForLoadingOfRequestedResource request: AVAssetResourceLoadingRequest
  ) -> Bool {
    var range = "bytes=0-1"
    if let data = request.dataRequest {
      range = "bytes=\(data.requestedOffset)-"
      if !data.requestsAllDataToEndOfResource {
        range += "\(data.requestedOffset + Int64(data.requestedLength) - 1)"
      }
    }
    var http = URLRequest(url: source)
    http.setValue(range, forHTTPHeaderField: "Range")
    let task = session.dataTask(with: http)
    transfers[task.taskIdentifier] = Transfer(request, task)
    task.resume()
    return true
  }

  func resourceLoader(
    _ resourceLoader: AVAssetResourceLoader, didCancel request: AVAssetResourceLoadingRequest
  ) {
    for (id, transfer) in transfers where transfer.request === request {
      transfers[id] = nil
      transfer.task.cancel()
    }
  }

  // MARK: URLSessionDataDelegate

  func urlSession(
    _ session: URLSession, task: URLSessionTask, willPerformHTTPRedirection response: HTTPURLResponse,
    newRequest request: URLRequest, completionHandler: @escaping (URLRequest?) -> Void
  ) {
    completionHandler(nil)
  }

  func urlSession(
    _ session: URLSession, dataTask: URLSessionDataTask, didReceive response: URLResponse,
    completionHandler: @escaping (URLSession.ResponseDisposition) -> Void
  ) {
    guard let transfer = transfers[dataTask.taskIdentifier] else { return completionHandler(.cancel) }
    guard let http = response as? HTTPURLResponse, http.statusCode == 206,
      let total = http.value(forHTTPHeaderField: "Content-Range")?.split(separator: "/").last,
      let size = Int64(total)
    else {
      transfers[dataTask.taskIdentifier] = nil
      transfer.request.finishLoading(with: URLError(.badServerResponse))
      return completionHandler(.cancel)
    }
    if let info = transfer.request.contentInformationRequest {
      info.contentType = http.mimeType.flatMap { UTType(mimeType: $0)?.identifier }
      info.contentLength = size
      info.isByteRangeAccessSupported = true
    }
    completionHandler(.allow)
  }

  func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, didReceive data: Data) {
    guard let transfer = transfers[dataTask.taskIdentifier] else { return }
    transfer.request.dataRequest?.respond(with: data)
    transfer.delivered += data.count
    let due = Double(transfer.delivered - Self.burstBytes) / Self.bytesPerSecond
    let wait = due - Date().timeIntervalSince(transfer.started)
    guard wait > 0.01 else { return }
    dataTask.suspend()
    queue.asyncAfter(deadline: .now() + wait) { dataTask.resume() }
  }

  func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: Error?) {
    guard let transfer = transfers.removeValue(forKey: task.taskIdentifier) else { return }
    if let error {
      transfer.request.finishLoading(with: error)
    } else {
      transfer.request.finishLoading()
    }
  }
}

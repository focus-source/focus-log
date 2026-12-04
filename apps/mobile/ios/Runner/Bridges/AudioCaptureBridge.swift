import AVFoundation
import Foundation

/// Pre-warmed AVAudioEngine capture bridge targeting <300 ms start latency (QA-09)
/// with RMS silence auto-stop and 15s max duration cap (QA-10).
final class AudioCaptureBridge: AudioCaptureApi {
  private let callbackApi: NativeBridgeCallbackApi?
  private let engine = AVAudioEngine()
  private var audioFile: AVAudioFile?
  private var currentFileUrl: URL?
  private var startTimestamp: CFAbsoluteTime = 0
  private var startLatencyMs: Int64 = 0
  private var isPrewarmed = false
  private var isRecording = false
  private var speechDetected = false
  private var lastSpeechTime: CFAbsoluteTime = 0
  private var stoppedBySilence = false
  private var hitMaxDuration = false
  private var silenceTimeoutSec: Double = 2.0
  private var maxDurationSecDouble: Double = 15.0

  init(callbackApi: NativeBridgeCallbackApi?) {
    self.callbackApi = callbackApi
  }

  func prewarmRecorder() async throws -> Int64 {
    let status = AVAudioApplication.shared.recordPermission
    if status == .denied {
      throw PigeonError(
        code: "MIC_PERMISSION_DENIED",
        message: "Microphone permission is required",
        details: nil
      )
    }

    let t0 = CFAbsoluteTimeGetCurrent()
    let session = AVAudioSession.sharedInstance()
    try session.setCategory(.playAndRecord, mode: .measurement, options: [.defaultToSpeaker, .allowBluetooth])
    try session.setActive(true)
    engine.prepare()
    isPrewarmed = true
    return Int64((CFAbsoluteTimeGetCurrent() - t0) * 1000.0)
  }

  func startInterruptionCapture(maxDurationSec: Int64, silenceTimeoutMs: Int64) async throws -> Int64 {
    if AVAudioApplication.shared.recordPermission == .denied {
      throw PigeonError(
        code: "MIC_PERMISSION_DENIED",
        message: "Microphone permission is required",
        details: nil
      )
    }

    let t0 = CFAbsoluteTimeGetCurrent()
    if !isPrewarmed {
      _ = try await prewarmRecorder()
    }

    let dir = FileManager.default.temporaryDirectory.appendingPathComponent("interruptions", isDirectory: true)
    try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
    let outUrl = dir.appendingPathComponent("intr_\(Int(Date().timeIntervalSince1970 * 1000)).caf")

    let inputNode = engine.inputNode
    let format = inputNode.outputFormat(forBus: 0)
    let outFile = try AVAudioFile(forWriting: outUrl, settings: format.settings)

    audioFile = outFile
    currentFileUrl = outUrl
    speechDetected = false
    stoppedBySilence = false
    hitMaxDuration = false
    silenceTimeoutSec = max(0.5, Double(silenceTimeoutMs) / 1000.0)
    maxDurationSecDouble = min(60.0, max(1.0, Double(maxDurationSec)))

    inputNode.removeTap(onBus: 0)
    inputNode.installTap(onBus: 0, bufferSize: 1024, format: format) { [weak self] buffer, _ in
      guard let self, self.isRecording else { return }
      try? outFile.write(from: buffer)

      let now = CFAbsoluteTimeGetCurrent()
      if let channelData = buffer.floatChannelData?[0] {
        let frameCount = Int(buffer.frameLength)
        var sumSquares: Float = 0
        for i in 0..<frameCount {
          let s = channelData[i]
          sumSquares += s * s
        }
        let rms = frameCount > 0 ? sqrt(sumSquares / Float(frameCount)) : 0
        if rms > 0.015 {
          self.speechDetected = true
          self.lastSpeechTime = now
        }
      }

      if now - self.startTimestamp >= self.maxDurationSecDouble {
        self.hitMaxDuration = true
        self.autoStopAndNotify()
      } else if self.speechDetected && (now - self.lastSpeechTime >= self.silenceTimeoutSec) {
        self.stoppedBySilence = true
        self.autoStopAndNotify()
      }
    }

    if !engine.isRunning {
      try engine.start()
    }

    startTimestamp = CFAbsoluteTimeGetCurrent()
    lastSpeechTime = startTimestamp
    startLatencyMs = Int64((startTimestamp - t0) * 1000.0)
    isRecording = true
    return startLatencyMs
  }

  private func autoStopAndNotify() {
    guard isRecording else { return }
    let result = finalizeCapture()
    guard let callbackApi else { return }
    Task { @MainActor in
      try? await callbackApi.onAutoCaptureStopped(result: result)
    }
  }

  func stopInterruptionCapture() async throws -> AudioCaptureResult {
    return finalizeCapture()
  }

  private func finalizeCapture() -> AudioCaptureResult {
    isRecording = false
    engine.inputNode.removeTap(onBus: 0)
    if engine.isRunning {
      engine.stop()
    }
    audioFile = nil

    let durationMs = max(0, Int64((CFAbsoluteTimeGetCurrent() - startTimestamp) * 1000.0))
    let path = currentFileUrl?.path ?? ""
    let fileSize: Int64
    if let url = currentFileUrl,
       let attrs = try? FileManager.default.attributesOfItem(atPath: url.path),
       let sizeNum = attrs[.size] as? NSNumber {
      fileSize = sizeNum.int64Value
    } else {
      fileSize = 0
    }

    return AudioCaptureResult(
      filePath: path,
      durationMs: durationMs,
      startLatencyMs: startLatencyMs,
      stoppedBySilence: stoppedBySilence,
      hitMaxDuration: hitMaxDuration,
      bytesWritten: fileSize,
      mimeType: "audio/mp4"
    )
  }

  func releaseRecorder() throws {
    _ = finalizeCapture()
    isPrewarmed = false
    try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
  }
}

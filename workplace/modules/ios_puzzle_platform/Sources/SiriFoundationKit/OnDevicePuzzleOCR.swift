import Foundation
import ImageIO
import Vision
#if canImport(Darwin)
import Darwin
#endif

public enum OCRAccuracy: Sendable {
    case fast
    case accurate
}

public struct OnDeviceOCRResult: Sendable, Equatable {
    public let redactedText: String
    public let durationMilliseconds: Int
    public let didTruncate: Bool
    public let sampledPeakWorkingSetBytes: UInt64?
}

public enum OnDevicePuzzleOCR {
    public static let maximumImageDimension = 4_096
    public static let maximumImagePixels = 16_777_216
    public static let maximumRecognizedCharacters = UserSharedPuzzleContext.maximumTextLength

    public static func recognize(
        image: SharedPuzzleImage,
        accuracy: OCRAccuracy = .fast
    ) throws -> OnDeviceOCRResult {
        guard let source = CGImageSourceCreateWithData(image.data as CFData, nil),
              CGImageSourceGetCount(source) > 0,
              let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any],
              let width = properties[kCGImagePropertyPixelWidth] as? Int,
              let height = properties[kCGImagePropertyPixelHeight] as? Int else {
            throw SharedPuzzleContextError.invalidImage
        }

        let pixelCount = width.multipliedReportingOverflow(by: height)
        guard width > 0, height > 0,
              width <= maximumImageDimension, height <= maximumImageDimension,
              !pixelCount.overflow, pixelCount.partialValue <= maximumImagePixels else {
            throw SharedPuzzleContextError.imageDimensionsExceeded
        }

        guard let cgImage = CGImageSourceCreateImageAtIndex(source, 0, nil) else {
            throw SharedPuzzleContextError.invalidImage
        }

        let memorySampler = ProcessMemorySampler()
        let start = DispatchTime.now().uptimeNanoseconds
        let request = VNRecognizeTextRequest()
        request.recognitionLevel = accuracy == .accurate ? .accurate : .fast
        request.usesLanguageCorrection = false
        try VNImageRequestHandler(cgImage: cgImage).perform([request])

        let recognizedLines = (request.results ?? []).compactMap { $0.topCandidates(1).first?.string }
        let recognizedText = recognizedLines.joined(separator: "\n")
        let didTruncate = recognizedText.count > maximumRecognizedCharacters
        let boundedText = String(recognizedText.prefix(maximumRecognizedCharacters))
        let elapsed = DispatchTime.now().uptimeNanoseconds - start
        let sampledPeakWorkingSetBytes = memorySampler.stop()

        return OnDeviceOCRResult(
            redactedText: PrivacyRedactor.redact(boundedText),
            durationMilliseconds: Int(elapsed / 1_000_000),
            didTruncate: didTruncate,
            sampledPeakWorkingSetBytes: sampledPeakWorkingSetBytes
        )
    }
}

private final class ProcessMemorySampler: @unchecked Sendable {
    private let lock = NSLock()
    private var peakBytes: UInt64 = 0
    private let timer: DispatchSourceTimer

    init() {
        timer = DispatchSource.makeTimerSource(queue: DispatchQueue.global(qos: .utility))
        timer.schedule(deadline: .now(), repeating: .milliseconds(5))
        timer.setEventHandler { [weak self] in self?.sample() }
        timer.resume()
    }

    deinit {
        timer.cancel()
    }

    func stop() -> UInt64? {
        timer.cancel()
        sample()
        lock.lock()
        defer { lock.unlock() }
        return peakBytes > 0 ? peakBytes : nil
    }

    private func sample() {
        #if canImport(Darwin)
        var info = task_vm_info_data_t()
        var count = mach_msg_type_number_t(MemoryLayout<task_vm_info_data_t>.size / MemoryLayout<integer_t>.size)
        let status = withUnsafeMutablePointer(to: &info) { pointer in
            pointer.withMemoryRebound(to: integer_t.self, capacity: Int(count)) { rebound in
                task_info(mach_task_self_, task_flavor_t(TASK_VM_INFO), rebound, &count)
            }
        }
        guard status == KERN_SUCCESS else { return }
        lock.lock()
        peakBytes = max(peakBytes, UInt64(info.phys_footprint))
        lock.unlock()
        #endif
    }
}

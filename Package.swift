// swift-tools-version:6.0
import PackageDescription

let package = Package(
    name: "Ponte",
    // macOS 15 because WaveformCore/Capture require it: the shared recording engine and the orb
    // maths were lifted out of Ponte and Thames into one tested package (see ../Waveform).
    platforms: [.macOS(.v15)],
    dependencies: [
        // The orb maths, the orb view and the recording engine, shared with Thames.
        // Transcription lives in its own package (see below) so Waveform stays
        // about drawing/capturing audio, not turning it into words.
        .package(url: "https://github.com/charlesponti/waveform.git", from: "0.5.4"),
        // The shared transcription engine (also Thames's European pack;
        // Parakeet inside today, name kept engine-agnostic). FluidAudio
        // comes in transitively through it.
        .package(url: "https://github.com/ponti-studios/transcribe.git", from: "0.1.0"),
        // Updates. The one network request the app makes, and only to fetch its own appcast — see #6. Sparkle's
        // product is a prebuilt binary target, so this pulls a signed framework rather than compiling one.
        .package(url: "https://github.com/sparkle-project/Sparkle", from: "2.6.0"),
    ],
    targets: [
        .executableTarget(
            name: "Ponte",
            dependencies: [
                .product(name: "WaveformCore", package: "waveform"),
                .product(name: "WaveformUI", package: "waveform"),
                .product(name: "WaveformCapture", package: "waveform"),
                .product(name: "Transcribe", package: "transcribe"),
                .product(name: "Sparkle", package: "Sparkle"),
            ],
            path: "Sources/Ponte",
            // The app's own code is Swift 5: the manifest has to be 6.0 to name macOS 15, but
            // strict concurrency across the AppKit paths is a separate, later job.
            swiftSettings: [.swiftLanguageMode(.v5)],
            linkerSettings: [
                .linkedFramework("Carbon"),
                .linkedFramework("AppKit"),
                .linkedFramework("AVFoundation"),
                .linkedFramework("ServiceManagement"),
            ]
        ),
        .testTarget(
            name: "PonteTests",
            dependencies: ["Ponte"],
            path: "Tests/PonteTests",
            swiftSettings: [.swiftLanguageMode(.v5)]
        )
    ]
)

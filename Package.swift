// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "NutritionKit",
    products: [
        .library(name: "NutritionKit", targets: ["NutritionKit"])
    ],
    targets: [
        .target(name: "NutritionKit"),
        .testTarget(name: "NutritionKitTests", dependencies: ["NutritionKit"])
    ]
)

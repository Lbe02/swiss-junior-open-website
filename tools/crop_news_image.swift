// Schneidet ein Hochformat-Bild (z.B. 4:5-Social-Grafik) für die Website-News
// auf Querformat 16:10 zu: nimmt den OBEREN Teil (Foto), der Textteil unten fällt weg.
// Bilder, die schon quer oder 16:10 sind, bleiben unverändert.
// Aufruf: swift tools/crop_news_image.swift assets/img/news-<slug>.jpg
import Foundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers

let path = CommandLine.arguments[1]
let url = URL(fileURLWithPath: path)
guard let src = CGImageSourceCreateWithURL(url as CFURL, nil),
      let img = CGImageSourceCreateImageAtIndex(src, 0, nil) else {
    print("Bild nicht lesbar: \(path)"); exit(1)
}
let target = img.width * 10 / 16
if img.height <= target {
    print("Unverändert (\(img.width)x\(img.height), schon Querformat)"); exit(0)
}
let cropped = img.cropping(to: CGRect(x: 0, y: 0, width: img.width, height: target))!
let dst = CGImageDestinationCreateWithURL(url as CFURL, UTType.jpeg.identifier as CFString, 1, nil)!
CGImageDestinationAddImage(dst, cropped, [kCGImageDestinationLossyCompressionQuality: 0.85] as CFDictionary)
CGImageDestinationFinalize(dst)
print("Zugeschnitten auf \(cropped.width)x\(cropped.height)")

import QtQuick

// Use the original transparent artwork in every placement, including the small icons.
Image {
    source: "arch-logo.png"
    fillMode: Image.PreserveAspectFit
    sourceSize.width: width < 40 ? 64 : 384
    smooth: true
    mipmap: true
    // Compensate for the transparent margin without cropping the artwork.
    scale: 1.28
}

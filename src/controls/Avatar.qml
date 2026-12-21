/*
 *  SPDX-FileCopyrightText: 2026 Marco Martin <mart@kde.org>
 *
 *  SPDX-License-Identifier: LGPL-2.0-or-later
 */

import QtQuick
import QtQuick.Controls as QQC
import QtQuick.Window
import org.kde.kirigami.templates as KT
import org.kde.kirigami.platform as Platform
import org.kde.kirigami.primitives as Primitives

KT.Avatar {
    id: root

    padding: 1

    contentItem: Item {
        QQC.Label {
            anchors.fill: parent

            visible: avatarImage.status !== Image.Ready

            text: Primitives.NameUtils.initialsFromString(root.name)
            textFormat: Text.PlainText
            color: root.color

            fontSizeMode: Text.Fit
            verticalAlignment: Text.AlignVCenter
            horizontalAlignment: Text.AlignHCenter
        }

        Primitives.Icon {
            anchors.fill: parent
            anchors.margins: Platform.Units.largeSpacing
            source: root.icon.name || root.icon.source

            visible: avatarImage.status !== Image.Ready && Primitives.NameUtils.isStringUnsuitableForInitials(root.name)

            color: root.color
        }

        Image {
            id: avatarImage

            readonly property real diameter: Math.min(width, height)

            anchors.fill: parent

            visible: status === Image.Ready

            source: root.source
            cache: root.cache
            asynchronous: root.asynchronous
            sourceSize {
                width: avatarImage.diameter * Screen.devicePixelRatio
                height: avatarImage.diameter * Screen.devicePixelRatio
            }

            fillMode: Image.PreserveAspectCrop
            mipmap: true


            layer {
                enabled: GraphicsInfo.api !== GraphicsInfo.Software
                textureSize: Qt.size(
                    avatarImage.diameter * Screen.devicePixelRatio,
                    avatarImage.diameter * Screen.devicePixelRatio
                )
                effect: Primitives.ShadowedTexture {
                    radius: Math.min(width, height)
                }
            }
        }
    }

    background: Rectangle {
        visible: !root.__showImage
        anchors.fill: parent
        radius: Math.min(width, height)

        border.width: avatarImage.visible ? 0 : 1
        border.color: root.color
        color: Platform.ColorUtils.tintWithAlpha(Platform.Theme.backgroundColor, border.color, 0.07)
    }
}

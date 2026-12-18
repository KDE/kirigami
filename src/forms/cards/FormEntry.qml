/*
 *  SPDX-FileCopyrightText: 2026 Marco Martin <mart@kde.org>
 *
 *  SPDX-License-Identifier: LGPL-2.0-or-later
 */

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC
import QtQuick.Templates as T
import org.kde.kirigami.platform as Platform
import org.kde.kirigami.primitives as Primitives
import org.kde.kirigami.layouts as KirigamiLayouts
import org.kde.kirigami.forms.private.templates as FT

FT.FormEntry {
    id: root

    implicitWidth: {
        const mainRowImplicitWidth = contentItemWrapper.implicitWidth
            + (leadingItemsLayout.visible ? leadingItemsLayout.implicitWidth + mainLayout.spacing : 0)
            + (trailingItemsLayout.visible ? trailingItemsLayout.implicitWidth + mainLayout.spacing : 0)
        return Math.max(mainRowImplicitWidth, Platform.Units.gridUnit * 15) + Platform.Units.largeSpacing * 2
    }
    implicitHeight: impl.implicitHeight

    Layout.fillWidth: true

    hovered: impl.hovered

    //Internal: never rely on this
    readonly property real __textLabelWidth: root.fullWidth ? 0 : label.implicitWidth

    QQC.Label {
        id: label
        anchors {
            top: parent.top
            right: impl.left
            rightMargin: (Application.layoutDirection === Qt.RightToLeft ? -impl.rightPadding : -impl.leftPadding) + Platform.Units.largeSpacing
            topMargin: root.contentItem.KirigamiLayouts.FormData.buddyFor.y + root.contentItem.KirigamiLayouts.FormData.buddyFor.height/2 - label.height/2 + contentItemWrapper.y + impl.topPadding
        }
        visible: text.length > 0 && !root.fullWidth && !(impl.formLayout?.__collapsed ?? true) && !mainLayout.gridGroup
        Primitives.MnemonicData.enabled: {
                const buddy = root.contentItem?.KirigamiLayouts.FormData.buddyFor as Item;
                if (buddy && buddy.enabled && buddy.visible && buddy.activeFocusOnTab) {
                    // Only set mnemonic if the buddy doesn't already have one.
                    const buddyMnemonic = buddy.Primitives.MnemonicData;
                    return !buddyMnemonic.label || !buddyMnemonic.enabled;
                } else {
                    return false;
                }
            }
        Primitives.MnemonicData.controlType: Primitives.MnemonicData.FormLabel
        Primitives.MnemonicData.label: root.title
        text: Primitives.MnemonicData.richTextLabel
        wrapMode: Text.WordWrap
        Accessible.name: Primitives.MnemonicData.plainTextLabel
        Accessible.labelFor: root.contentItem
        Shortcut {
            sequence: label.Primitives.MnemonicData.sequence
            onActivated: {
                const buddy = root.contentItem?.KirigamiLayouts.FormData.buddyFor;
                buddy.forceActiveFocus(Qt.ShortcutFocusReason);

                if (buddy instanceof T.AbstractButton) {
                    buddy.animateClick();
                } else if (buddy instanceof T.ComboBox) {
                    buddy.popup.open();
                }
            }
        }
    }

    T.ItemDelegate {
        id: impl
        anchors.fill: parent
        implicitWidth: mainLayout.implicitWidth + leftPadding + rightPadding
        // Same height for items with or without icon
        implicitHeight: Math.max(mainLayout.implicitHeight, Platform.Units.iconSizes.smallMedium) + topPadding + bottomPadding
        padding: formGroup?.background?.visible ? Platform.Units.largeSpacing : 0

        leftPadding: !impl.formLayout || impl.formLayout.__collapsed || root.fullWidth || Application.layoutDirection === Qt.RightToLeft
            ? padding
            : (root.parent?.__assignedWidthForLabels > 0 ? root.parent?.__assignedWidthForLabels + padding * 2 : padding)
        rightPadding: !impl.formLayout || impl.formLayout.__collapsed || root.fullWidth || Application.layoutDirection === Qt.LeftToRight
            ? padding
            : (root.parent?.__assignedWidthForLabels > 0 ? root.parent?.__assignedWidthForLabels + padding * 2 : padding)

        readonly property Form formLayout: {
            let candidate = root.parent
            while (candidate) {
                if (candidate instanceof Form) {
                    return candidate as Form;
                }
                candidate = candidate.parent
            }
            return null
        }
        readonly property Item formGroup: {
            let candidate = root.parent;
            while (candidate) {
                if (candidate instanceof FormGroup || candidate instanceof GridFormGroup) {
                    return candidate;
                }
                candidate = candidate.parent
            }
            console.warn("Warning: FormEntry not inside a FormGroup")
            return null
        }

        hoverEnabled: !Platform.Settings.hasTransientTouchInput

        onClicked: {
            if (!root.clickEnabled) {
                return;
            }
            const buddy = root.contentItem?.KirigamiLayouts.FormData.buddyFor;
            if (!buddy.enabled) {
                return;
            }
            buddy.forceActiveFocus(Qt.ShortcutFocusReason);
            if (buddy instanceof T.AbstractButton) {
                buddy.animateClick();
            } else if (buddy instanceof T.ComboBox) {
                if (buddy.popup.visible) {
                    buddy.popup.close();
                } else {
                    buddy.popup.open();
                }
            }

            root.clicked()
        }

        contentItem: GridLayout {
            id: mainLayout
            readonly property real spacing: Platform.Units.mediumSpacing
            readonly property GridFormGroup gridGroup: formGroup as GridFormGroup
            readonly property Item formGroup: {
                let candidate = root.parent;
                while (candidate) {
                    if (candidate instanceof FormGroup || candidate instanceof GridFormGroup) {
                        return candidate;
                    }
                    candidate = candidate.parent
                }
                console.warn("Warning: FormEntry not inside a FormGroup")
                return null
            }
            columnSpacing: 0
            rowSpacing: 0
            columns: 1 + leadingItemsLayout.visible + trailingItemsLayout.visible
            QQC.Label {
                id: inlineLabel
                Layout.fillWidth: true
                Layout.columnSpan: mainLayout.columns
                Layout.bottomMargin: (width > 0 && inlineLabel.visible) ? mainLayout.spacing : 0
                visible: text.length > 0 && (root.fullWidth || (impl.formLayout?.__collapsed ?? true) || mainLayout.gridGroup)
                text: label.Primitives.MnemonicData.richTextLabel
                wrapMode: Text.WordWrap
                Accessible.name: label.Primitives.MnemonicData.plainTextLabel
                Accessible.labelFor: root.contentItem
            }
            RowLayout {
                id: leadingItemsLayout
                Layout.rowSpan: subtitleLabel.visible ? 2 : 1
                Layout.maximumWidth: children.some(child => child.visible) ? -1 : 0
                visible: children.length > 0
                spacing: parent.spacing
                children: root.leadingItems
            }
            QQC.Control {
                id: contentItemWrapper

                leftPadding: contentItem.Layout.leftMargin
                rightPadding: contentItem.Layout.rightMargin
                topPadding: contentItem.Layout.topMargin
                bottomPadding: contentItem.Layout.bottomMargin

                spacing: parent.spacing // Ensure that `contentItem.parent.spacing` works
                implicitWidth: contentItem.Layout.preferredWidth > 0 ? contentItem.Layout.preferredWidth : contentItem.implicitWidth
                Layout.fillWidth: contentItem.Layout.fillWidth
                Layout.minimumWidth: contentItem.Layout.minimumWidth
                Layout.preferredWidth: contentItem.Layout.preferredWidth
                Layout.maximumWidth: contentItem.Layout.maximumWidth

                Layout.leftMargin: leadingItemsLayout.width > 0 ? mainLayout.spacing : 0
                Layout.rightMargin: trailingItemsLayout.width > 0 ? mainLayout.spacing : 0

                Layout.alignment: Qt.AlignVCenter
                visible: contentItem
                contentItem: root.contentItem
            }

            RowLayout {
                id: trailingItemsLayout
                Layout.rowSpan: subtitleLabel.visible ? 2 : 1
                Layout.minimumWidth: visible ? implicitWidth : 0
                Layout.maximumWidth: children.some(child => child.visible) ? -1 : 0
                Layout.alignment: Qt.AlignVCenter | Qt.AlignRight
                visible: children.length > 0
                spacing: parent.spacing
                children: root.trailingItems
            }

            QQC.Label {
                id: subtitleLabel
                Layout.fillWidth: true
                Layout.topMargin: mainLayout.spacing
                visible: text.length > 0
                color: Platform.Theme.disabledTextColor
                text: root.subtitle
                wrapMode: Text.WordWrap
                elide: Text.ElideRight
                leftPadding: Application.layoutDirection === Qt.LeftToRight && !(root.contentItem.KirigamiLayouts.FormData.buddyFor instanceof QQC.Switch)
                    ? (root.contentItem.KirigamiLayouts.FormData.buddyFor?.indicator?.width ?? 0) + (root.contentItem.KirigamiLayouts.FormData.buddyFor?.spacing ?? 0)
                    : padding
                rightPadding: Application.layoutDirection === Qt.LeftToRight && root.contentItem.KirigamiLayouts.FormData.buddyFor instanceof QQC.Switch
                    ? (root.contentItem.KirigamiLayouts.FormData.buddyFor?.indicator?.width ?? 0) + (root.contentItem.KirigamiLayouts.FormData.buddyFor?.spacing ?? 0)
                    : padding
                onLinkActivated: (link) => Qt.openUrlExternally(link)
                HoverHandler {
                    cursorShape: parent.hoveredLink.length > 0 ? Qt.PointingHandCursor : Qt.ArrowCursor
                }
            }
        }

        background: Rectangle {
            color: Platform.Theme.textColor
            opacity: root.clickEnabled && root.enabled && root.contentItem.enabled && (impl.hovered || impl.down) ? (impl.down || root.contentItem?.KirigamiLayouts.FormData.buddyFor?.down ? 0.1 : 0.05) : 0
            readonly property bool first: root.parent?.children[0] === root
            readonly property bool last: root.parent?.children[root.parent.children.length - 1] === root
            topLeftRadius: first ? Platform.Units.cornerRadius : 0
            topRightRadius: topLeftRadius
            bottomLeftRadius: last ? Platform.Units.cornerRadius : 0
            bottomRightRadius: bottomLeftRadius
        }
    }
}

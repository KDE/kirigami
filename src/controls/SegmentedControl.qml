/*
 *  SPDX-FileCopyrightText: 2026 Marco Martin <notmart@gmail.com>
 *
 *  SPDX-License-Identifier: LGPL-2.0-or-later
 */

import QtQuick
import QtQuick.Controls as QQC
import QtQuick.Window
import QtQuick.Layouts
import org.kde.kirigami.controls as KC
import org.kde.kirigami.platform as Platform
import org.kde.kirigami.primitives as Primitives
import org.kde.kirigami.layouts as KL
import org.kde.kirigami.templates as KT
import org.kde.kirigami.private as KP

KT.SegmentedControl {
    id: root

    spacing: -1
    delegate: Component {
        id: customButtonDelegate
        QQC.ToolButton {
            id: button

            Layout.fillWidth: true
            spacing: Platform.Units.smallSpacing
            padding: 5 // This hardcoded 5 is to match current breeze qstyle buttons
            implicitHeight: icon.implicitHeight + topPadding + bottomPadding

            action: parent.modelData
            display: action.displayHint & KL.DisplayHint.IconOnly ? QQC.AbstractButton.IconOnly : QQC.AbstractButton.TextBesideIcon
            contentItem: RowLayout {
                id: buttonLayout

                readonly property string labelText: button.Primitives.MnemonicData.richTextLabel

                readonly property int defaultIconSize: button.flat ? Platform.Units.iconSizes.smallMedium : Platform.Units.iconSizes.small

                // Can't rely on the transient Item::visible property
                readonly property bool iconVisible: icon.source.toString() !== "" && button.display !== QQC.Button.TextOnly
                readonly property bool labelVisible: labelText !== "" && button.display !== QQC.Button.IconOnly

                spacing: button.spacing

                GridLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.alignment: Qt.AlignCenter
                    columns: button.display == QQC.Button.TextBesideIcon ? 2 : 1
                    rowSpacing: button.spacing
                    columnSpacing: rowSpacing

                    Primitives.Icon {
                        id: icon

                        Layout.alignment: Qt.AlignCenter

                        Layout.fillWidth: button.display !== QQC.Button.TextBesideIcon || buttonLayout.labelText === ""
                        Layout.fillHeight: true

                        Layout.minimumWidth: Math.min(buttonLayout.width, buttonLayout.height, implicitWidth)
                        Layout.minimumHeight: Math.min(buttonLayout.width, buttonLayout.height, implicitHeight)

                        Layout.maximumWidth: button.icon.width > 0 ? button.icon.width : Number.POSITIVE_INFINITY
                        Layout.maximumHeight: button.icon.height > 0 ? button.icon.height : Number.POSITIVE_INFINITY

                        implicitWidth: button.icon.width > 0 ? button.icon.width : buttonLayout.defaultIconSize
                        implicitHeight: button.icon.height > 0 ? button.icon.height : buttonLayout.defaultIconSize
                        visible: buttonLayout.iconVisible
                        source: button.icon.name !== "" ? button.icon.name : button.icon.source
                        color: button.icon.color
                    }
                    QQC.Label {
                        id: label
                        Layout.alignment: Qt.AlignCenter
                        Layout.fillHeight: true
                        visible: buttonLayout.labelVisible
                        text: buttonLayout.labelText
                        font: button.font
                        color: Platform.Theme.textColor
                        horizontalAlignment: button.display !== QQC.Button.TextUnderIcon && buttonLayout.iconVisible ? Text.AlignLeft : Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        elide: Text.ElideRight
                    }
                }
                Primitives.Icon {
                    visible: button.Accessible.role === Accessible.ButtonMenu && buttonLayout.labelVisible
                    Layout.preferredWidth: Platform.Units.iconSizes.small
                    Layout.preferredHeight: Layout.preferredWidth
                    Layout.alignment: Qt.AlignCenter
                    source: "usermenu-down-symbolic"
                }
            }
            background: Primitives.ShadowedRectangle {
                id: buttonBackground
                color: {
                    if (button.down || button.checked) {
                        return Platform.ColorUtils.linearInterpolation(
                                Platform.Theme.backgroundColor,
                                Platform.Theme.textColor,
                                0.1
                            );
                    }
                    return Platform.Theme.backgroundColor;
                }

                border {
                    color: {
                        if (button.hovered) {
                            return Platform.Theme.hoverColor;
                        } else if (button.activeFocus && (button.focusReason === Qt.TabFocusReason || button.focusReason === Qt.BacktabFocusReason)) {
                            return Platform.Theme.focusColor;
                        }
                        return Platform.ColorUtils.linearInterpolation(
                            Platform.Theme.backgroundColor,
                            Platform.Theme.textColor,
                            Platform.Theme.frameContrast
                        );
                    }
                    width: 1
                }
                corners {
                    topLeftRadius: button.parent.x === 0 ? Platform.Units.cornerRadius : 0
                    bottomLeftRadius: button.parent.x === 0 ? Platform.Units.cornerRadius : 0
                    topRightRadius: button.parent.x + button.parent.width >= button.parent.parent.width ? Platform.Units.cornerRadius : 0
                    bottomRightRadius: button.parent.x + button.parent.width >= button.parent.parent.width ? Platform.Units.cornerRadius : 0
                }
                shadow {
                    color: Qt.rgba(0, 0, 0, 0.15)
                    size: button.down || button.checked || !Window.active ? 0 : 1
                    yOffset: 1
                }
            }

            QQC.ToolTip {
                visible: button.hovered && text.length > 0 && !(button.menu && button.menu.visible) && !button.pressed && !Platform.Settings.hasTransientTouchInput
                text: {
                    const a = button.action;
                    const ka = a as KC.Action
                    if (a) {
                        let tooltip;
                        // Use the defiend tooltip, otherwise fallback to the action's text where applicable.
                        // If the action has no text (bad!) then display the shortcut if defined. Ultimately display no tooltip in the worst case.
                        if (ka?.tooltip && KP.ActionHelper.hasUsefulToolTip(ka.tooltip, a.text)) {
                            tooltip = ka.tooltip;
                        } else if (a.text && button.display === QQC.Button.IconOnly) {
                            tooltip = a.text;
                        } else if (a.shortcut) {
                            return qsTranslate("@info:tooltip %1 is a keyboard shorcut", "Trigger this action with %1").arg(KP.ActionHelper.translatedKeysFromShortcut(a.shortcut));
                        } else {
                            return "";
                        }

                        // Add shortcut to an existing tooltip if defined.
                        if (a.shortcut) {
                            tooltip = qsTranslate("@info:tooltip %1 is the tooltip of an action, %2 is its keyboard shorcut", "%1 (%2)").arg(tooltip).arg(KP.ActionHelper.translatedKeysFromShortcut(a.shortcut));
                        }
                        return tooltip;
                    }
                    return "";
                }
            }
        }
    }
}

/*
 *  SPDX-FileCopyrightText: 2021 Han Young <hanyoung@protonmail.com>
 *  SPDX-FileCopyrightText: 2022 Carl Schwan <carl@carlschwan.eu>
 *  SPDX-FileCopyrightText: 2026 James Graham <james.h.graham@protonmail.com>
 *
 *  SPDX-License-Identifier: LGPL-2.1-only OR LGPL-3.0-only OR LicenseRef-KDE-Accepted-LGPL
 */

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts

import org.kde.kirigami.platform as Platform
import org.kde.kirigami.primitives as Primitives
import org.kde.kirigami.templates as KT

KT.TimePicker {
    id: root

    implicitWidth: implicitContentWidth
    implicitHeight: implicitContentHeight

    contentItem: GridLayout {
        rows: root.showLabels ? 2 : 1
        columns: _private.isAmPm ? 4 : 3

        QQC2.Label {
            id: hourLabel
            Layout.row: 0
            Layout.column: 0
            visible: root.showLabels
            text: qsTr("Hours")
            Accessible.ignored: true
        }
        QQC2.Label {
            id: minuteLabel
            Layout.column: 2
            visible: root.showLabels
            text: qsTr("Minutes")
            Accessible.ignored: true
        }
        TimeField {
            id: hoursInput
            Layout.row: root.showLabels ? 1 : 0
            Layout.column: 0
            Layout.minimumWidth: Math.max(implicitWidth, hourLabel.implicitWidth, minuteLabel.implicitWidth)
            Layout.minimumHeight: Math.max(implicitHeight, amPmRow.implicitHeight)
            from: _private.isAmPm ? 1 : 0
            to: _private.isAmPm ? 12 : 23
            value: _private.isAmPm ? (root.currentTime.getHours() % 12 || 12) : root.currentTime.getHours()
            onValueEdited: value => root.currentTime.setHours(_private.isAmPm ? value % 12 + (root.currentTime.getHours() >= 12 ? 12 : 0) : value)
            focus: true
            KeyNavigation.tab: minutesInput
            Accessible.name: hourLabel.text
        }
        QQC2.Label {
            Layout.row: root.showLabels ? 1 : 0
            Layout.column: 1
            text: qsTr(":")
            font: root.font
            verticalAlignment: Text.AlignVCenter
            Accessible.ignored: true
        }
        TimeField {
            id: minutesInput
            Layout.row: root.showLabels ? 1 : 0
            Layout.column: 2
            Layout.minimumWidth: Math.max(implicitWidth, hourLabel.implicitWidth, minuteLabel.implicitWidth)
            Layout.minimumHeight: Math.max(implicitHeight, amPmRow.implicitHeight)
            from: 0
            to: 59
            value: root.currentTime.getMinutes()
            onValueEdited: value => root.currentTime.setMinutes(value)
            KeyNavigation.tab: _private.isAmPm ? amButton : null
            Accessible.name: minuteLabel.text
        }
        // FIXME: This really wants to be a SegmentedButton but that isn't in Kirigami yet
        // change when available https://invent.kde.org/frameworks/kirigami/-/merge_requests/2243
        RowLayout {
            id: amPmRow
            Layout.row: root.showLabels ? 1 : 0
            Layout.column: 3
            visible: _private.isAmPm
            spacing: 0
            QQC2.ButtonGroup {
                id: periodGroup
            }
            QQC2.AbstractButton {
                id: amButton
                readonly property bool highlightBackground: down || checked
                readonly property bool highlightBorder: enabled && down || checked || visualFocus || hovered
                Layout.fillHeight: true
                Layout.fillWidth: true
                Layout.minimumWidth: Math.max(implicitWidth, pmButton.implicitWidth)
                leftPadding: Platform.Units.largeSpacing
                rightPadding: Platform.Units.largeSpacing
                topPadding: Platform.Units.mediumSpacing
                bottomPadding: Platform.Units.mediumSpacing

                KeyNavigation.tab: pmButton

                text: root.locale.amText
                checkable: true
                checked: root.currentTime.getHours() < 12
                QQC2.ButtonGroup.group: periodGroup

                onClicked: root.currentTime.setHours(root.currentTime.getHours() % 12)

                contentItem: QQC2.Label {
                    text: amButton.text
                }
                background: Primitives.ShadowedRectangle {
                    color: if (amButton.highlightBackground) {
                        return Qt.alpha(Platform.Theme.highlightColor, 0.3);
                    } else {
                        return Platform.Theme.alternateBackgroundColor;
                    }
                    corners {
                        topLeftRadius: Platform.Units.cornerRadius
                        bottomLeftRadius: Platform.Units.cornerRadius
                        bottomRightRadius: 0
                        topRightRadius: 0
                    }
                    shadow {
                        size: radius * 2
                        color: Qt.rgba(0, 0, 0, 0.3)
                        yOffset: 1
                    }
                    border {
                        width: 1
                        color: if (amButton.highlightBorder) {
                            return Platform.Theme.focusColor
                        } else {
                            return Platform.ColorUtils.linearInterpolation(Platform.Theme.backgroundColor, Platform.Theme.textColor, Platform.Theme.frameContrast);
                        }
                    }
                }
            }
            QQC2.AbstractButton {
                id: pmButton
                readonly property bool highlightBackground: down || checked
                readonly property bool highlightBorder: enabled && down || checked || visualFocus || hovered
                Layout.fillHeight: true
                Layout.fillWidth: true
                Layout.minimumWidth: Math.max(implicitWidth, amButton.implicitWidth)
                leftPadding: Platform.Units.largeSpacing
                rightPadding: Platform.Units.largeSpacing
                topPadding: Platform.Units.mediumSpacing
                bottomPadding: Platform.Units.mediumSpacing

                text: root.locale.pmText
                display: QQC2.Button.TextOnly
                checkable: true
                checked: root.currentTime.getHours() >= 12
                QQC2.ButtonGroup.group: periodGroup

                onClicked: root.currentTime.setHours(root.currentTime.getHours() % 12 + 12)

                contentItem: QQC2.Label {
                    text: pmButton.text
                }
                background: Primitives.ShadowedRectangle {
                    color: if (pmButton.highlightBackground) {
                        return Qt.alpha(Platform.Theme.highlightColor, 0.3);
                    } else {
                        return Platform.Theme.alternateBackgroundColor;
                    }
                    corners {
                        topLeftRadius: 0
                        bottomLeftRadius: 0
                        bottomRightRadius: Platform.Units.cornerRadius
                        topRightRadius: Platform.Units.cornerRadius
                    }
                    shadow {
                        size: radius * 2
                        color: Qt.rgba(0, 0, 0, 0.3)
                        yOffset: 1
                    }
                    border {
                        width: 1
                        color: if (pmButton.highlightBorder) {
                            return Platform.Theme.focusColor
                        } else {
                            return Platform.ColorUtils.linearInterpolation(Platform.Theme.backgroundColor, Platform.Theme.textColor, Platform.Theme.frameContrast);
                        }
                    }
                }
            }
        }
    }

    QtObject {
        id: _private

        readonly property bool isAmPm: root.locale.timeFormat().toLowerCase().includes("ap")

        component TimeField: QQC2.TextField {
            id: field

            required property int value
            required property int from
            required property int to
            readonly property string formattedValue: {
                const s = root.locale.toString(value);
                if (s.length < 2 && root.locale.zeroDigit === "0")
                    return "0" + s;
                return s;
            }

            signal valueEdited(int value)

            function commit(): void {
                if (text.length > 0) {
                    const number = Number.fromLocaleString(root.locale, text);
                    valueEdited(Math.max(from, Math.min(to, number)));
                }
                text = Qt.binding(() => field.formattedValue);
            }

            implicitWidth: fontMetrics.advanceWidth("00") + leftPadding + rightPadding
            implicitHeight: fontMetrics.height + topPadding + bottomPadding
            text: formattedValue
            font: root.font
            horizontalAlignment: TextInput.AlignHCenter
            inputMethodHints: Qt.ImhDigitsOnly
            selectByMouse: true
            maximumLength: 2

            validator: IntValidator {
                bottom: field.from
                top: field.to
                locale: root.locale.name
            }
            onTextEdited: {
                // Keep value changes from formatting the text during an edit.
                text = text;
                if (text.length === 0 || !acceptableInput) {
                    return;
                }
                const number = Number.fromLocaleString(root.locale, text);
                if (number >= from && number <= to) {
                    valueEdited(number);
                }
            }
            onActiveFocusChanged: {
                if (activeFocus) {
                    selectAll();
                } else {
                    commit();
                }
            }

            Keys.onReturnPressed: commit()
            Keys.onEnterPressed: commit()

            FontMetrics {
                id: fontMetrics
                font: root.font
            }
        }
    }
}

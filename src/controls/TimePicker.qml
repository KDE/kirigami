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
import org.kde.kirigami.controls as KC
import org.kde.kirigami.templates as KT

KT.TimePicker {
    id: root

    implicitWidth: implicitContentWidth
    implicitHeight: implicitContentHeight

    onActiveFocusChanged: if (activeFocus) {
        timeField.forceActiveFocus();
    }

    contentItem: GridLayout {
        rows: root.showLabels ? 2 : 1
        columns: _private.isAmPm ? 2 : 1

        QQC2.Label {
            id: timeLabel
            Layout.row: 0
            Layout.column: 0
            Layout.minimumWidth: Math.max(implicitWidth, timeLabel.implicitWidth)
            visible: root.showLabels
            text: qsTr("Hour : Minute")
            font: root.labelFont
            Accessible.ignored: true
        }
        QQC2.TextField {
            id: timeField
            Layout.row: 1
            Layout.column: 0
            Layout.fillWidth: true
            Layout.minimumWidth: Math.max(implicitWidth, timeLabel.implicitWidth)
            implicitWidth: fontMetrics.advanceWidth("00:00") + leftPadding + rightPadding
            implicitHeight: fontMetrics.height + topPadding + bottomPadding
            inputMask: "00:00"
            inputMethodHints: Qt.ImhTime
            validator: RegularExpressionValidator {
                regularExpression: _private.isAmPm ? /((0[1-9])|(1[012])):([0-5][0-9])/ : /(([01][0-9])|(2[0-3])):([0-5][0-9])/
            }
            text: _private.textForTime(root.time)
            onTextEdited: _private.setTimeFromText()
            onActiveFocusChanged: if (activeFocus) {
                cursorPosition = 0;
            }

            FontMetrics {
                id: fontMetrics
                font: root.font
            }
        }
        KC.SegmentedControl {
            id: amPmRow
            Platform.Theme.colorSet: Platform.Theme.View
            Platform.Theme.inherit: false
            visible: _private.isAmPm
            exclusive: true
            QQC2.Action {
                id: amAction
                text: root.locale.amText
                checkable: true
                checked: root.time.getHours() < 12
                onTriggered: root.time.setHours(root.time.getHours() % 12)
            }
            QQC2.Action {
                id: pmAction
                text: root.locale.pmText
                checkable: true
                checked: root.time.getHours() >= 12
                onTriggered: root.time.setHours(root.time.getHours() % 12 + 12)
            }
        }
    }

    QtObject {
        id: _private

        readonly property bool isAmPm: root.locale.timeFormat().toLowerCase().includes("ap")

        function textForTime(time) : string {
            let hours = time.getHours();
            if (isAmPm && hours > 12) {
                hours -= 12;
                if (hours === 0) {
                    // Because midnight and midday are 12 not 0 in am/pm time.
                    hours = 12;
                }
            }
            const hoursString = (hours < 10 ? "0" : "") + Number(hours).toLocaleString(Qt.locale(), "f", 0);
            const minutes = root.time.getMinutes();
            const minutesString = (minutes < 10 ? "0" : "") + Number(minutes).toLocaleString(Qt.locale(), "f", 0);
            return hoursString + ":" + minutesString;
        }

        function setTimeFromText() : string {
            const parts = timeField.text.split(":");
            if (parts.length !== 2) {
                return new Date();
            }
            let hours = Number(parts[0]);
            if (isAmPm && amPmRow.checkedAction === pmAction) {
                hours += 12;
                if (hours > 23) {
                    // Because midnight and midday are 12 not 0 in am/pm time.
                    hours = 0;
                }
            }
            const minutes = Number(parts[1]);
            root.time.setHours(hours, minutes);
        }
    }
}

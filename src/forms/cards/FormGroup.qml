/*
 *  SPDX-FileCopyrightText: 2026 Marco Martin <mart@kde.org>
 *
 *  SPDX-License-Identifier: LGPL-2.0-or-later
 */

import QtQuick
import QtQuick.Controls as QQC
import QtQuick.Layouts
import org.kde.kirigami.controls as KC
import org.kde.kirigami.platform as Platform
import org.kde.kirigami.layouts as KirigamiLayouts
import org.kde.kirigami.forms.private.templates as FT

FT.FormGroup {
    id: root

    Layout.fillWidth: true

    default property alias entries: innerLayout.data
    // remove the margins in order to not have relayouting loops
    implicitWidth: Math.max(Platform.Units.gridUnit * 30, layout.implicitWidth - Layout.leftMargin - Layout.rightMargin + (innerLayout.allChildrenFullWidth ? 0 : __assignedWidthForLabels) + Platform.Units.largeSpacing)
    implicitHeight: layout.implicitHeight

    readonly property real __maxTextLabelWidth: innerLayout.labelWidth
    property alias __assignedWidthForLabels: innerLayout.__assignedWidthForLabels

    KirigamiLayouts.HeaderFooterLayout {
        id: layout
        anchors.fill: parent
        property ColumnLayout parentLayout: root.parent as ColumnLayout
        spacing: Platform.Units.smallSpacing
        implicitWidth: innerLayout.implicitWidth + __assignedWidthForLabels

        header: RowLayout {
            width: layout.width
            KC.Heading {
                level: 5
                leftPadding: Platform.Units.cornerRadius
                font.weight: Font.DemiBold
                visible: text.length > 0
                text: root.title
            }
            KC.ActionToolBar {
                Layout.preferredHeight: Math.max(implicitHeight, buttonSpacer.implicitHeight)
                Layout.fillWidth: true
                alignment: Qt.AlignRight
                actions: root.titleActions
            }
            //This control is purely for a size hint
            QQC.ToolButton {
                id: buttonSpacer
                visible: false
                icon.name: "go-previous"
            }
        }
        contentItem: ColumnLayout {
            id: innerLayout
            property real labelWidth: 0
            property real __assignedWidthForLabels: 0
            property bool allChildrenFullWidth: true
            onImplicitWidthChanged: {
                let w = 0;
                allChildrenFullWidth = true
                for (let entry of children) {
                    w = Math.max(w, entry?.__textLabelWidth ?? 0);
                    allChildrenFullWidth = allChildrenFullWidth && entry?.fullWidth;
                }
                labelWidth = w;
            }
            spacing: 0
        }
    }

    background: KC.AbstractCard {}

    Binding {
        when: root.background !== null
        root.background {
            parent: root
            z: -1
            anchors.fill: root.background.parent
            anchors.topMargin: innerLayout.y
        }
    }
}

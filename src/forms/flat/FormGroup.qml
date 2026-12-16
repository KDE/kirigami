/*
 *  SPDX-FileCopyrightText: 2025 Marco Martin <mart@kde.org>
 *
 *  SPDX-License-Identifier: LGPL-2.0-or-later
 */

import QtQuick
import QtQuick.Layouts
import org.kde.kirigami.controls as KirigamiControls
import org.kde.kirigami.platform as Platform
import org.kde.kirigami.primitives as Primitives
import org.kde.kirigami.forms.private.templates as FT


FT.FormGroup {
    id: root

    Layout.fillWidth: true

    // Don't document this, should never be used directly
    default property alias entries: innerLayout.data
    implicitWidth: layout.implicitWidth + (innerLayout.allChildrenFullWidth ? 0 : __assignedWidthForLabels)
    implicitHeight: layout.implicitHeight

    // Internal
    readonly property real __maxTextLabelWidth: innerLayout.labelWidth
    // Internal
    property real __assignedWidthForLabels: 0
    // Internal
    readonly property real __formSpacing: root.parent?.spacing ?? Platform.Units.largeSpacing + Platform.Units.smallSpacing

    background: Item {}

    ColumnLayout {
        id: layout
        anchors.fill: parent
        spacing: 0
        Primitives.Separator {
            visible: root.parent?.visibleChildren[0] !== root && root.title.length === 0
            Layout.fillWidth: true
            Layout.margins: Platform.Units.largeSpacing
            Layout.topMargin: root.__formSpacing
            Layout.bottomMargin: root.__formSpacing
        }
        RowLayout {
            Layout.fillWidth: true
            KirigamiControls.Heading {
                Layout.fillWidth: true
                Layout.topMargin: root.__formSpacing
                Layout.bottomMargin: Platform.Units.largeSpacing
                level: 3
                horizontalAlignment: toolBar.actions.length === 0 ? Text.AlignHCenter : Text.AlignLeft
                type: KirigamiControls.Heading.Primary
                visible: text.length > 0
                text: root.title
            }
            KirigamiControls.ActionToolBar {
                id: toolBar
                Layout.fillWidth: true
                flat: false
                alignment: Qt.AlignRight
                actions: root.titleActions
            }
        }
        ColumnLayout {
            id: innerLayout
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredWidth: innerLayout.implicitWidthWithInvisible
            Layout.preferredHeight: innerLayout.implicitHeight
            property real labelWidth: 0
            // Consider also invisible items when
            property real implicitWidthWithInvisible: 0
            property bool allChildrenFullWidth: true
            onImplicitWidthChanged: {
                let w = 0;
                implicitWidthWithInvisible = 0;
                allChildrenFullWidth = true;
                for (let entry of children) {
                    w = Math.max(w, entry?.__textLabelWidth ?? 0);
                    implicitWidthWithInvisible = Math.max(implicitWidthWithInvisible, entry.implicitWidth, entry.Layout.preferredWidth);
                    allChildrenFullWidth = allChildrenFullWidth && (entry?.fullWidth ?? true);
                }
                labelWidth = w;
            }
            spacing: Platform.Units.smallSpacing
        }
    }
}

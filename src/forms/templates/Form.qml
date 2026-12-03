/*
 *  SPDX-FileCopyrightText: 2026 Marco Martin <mart@kde.org>
 *
 *  SPDX-License-Identifier: LGPL-2.0-or-later
 */

import QtQuick
import QtQuick.Layouts
import org.kde.kirigami.platform as Platform
import org.kde.kirigami.forms as Forms
import org.kde.kirigami.controls as KC

/*!
  \qmltype Form
  \inqmlmodule org.kde.kirigami.forms

  \brief The base class for Form conforming to the
  Kirigami Human Interface Guidelines.

  This is the base element for forms, used for instance in settings pages.
  We usually have a Page that contains a single Form,
  which in turn contains one or more FormGroup, each formGroup containing one or more FormEntry.

  Example usage:
  \qml
  import QtQuick.Controls as QQC
  import org.kde.kirigami as Kirigami

  Kirigami.Form {
    Kirigami.FormGroup {
        title: "Global Settings"
        Kirigami.FormEntry {
            contentItem: QQC.CheckBox {
                text: "Show Sidebar"
            }
        }
        Kirigami.FormEntry {
            contentItem: QQC.CheckBox {
                text: "Auto Save"
            }
        }
    }
    Kirigami.FormGroup {
        title: "Theme Options"
        Kirigami.FormEntry {
            title: "Colors"
            contentItem: QQC.CheckBox {
                text: "Dark Theme"
            }
        }
        Kirigami.FormSeparator {}
        Kirigami.FormEntry {
            contentItem: QQC.CheckBox {
                text: "High Contrast"
            }
        }
        ...
    }
  }
  \endqml
  \sa FormGroup
  \sa FormEntry
  \since 6.24
*/
Item {
    id: root

    // Implementation detail, don't document
    default property alias entries: layout.data
    Accessible.role: Accessible.Form

    implicitWidth: layout.implicitWidth + Platform.Units.smallSpacing * 2
    implicitHeight: layout.implicitHeight + Platform.Units.smallSpacing * 2

    // Internal, don't document
    property bool __collapsed: false

    /*!
      \qmlproperty bool Form::wideMode
      \brief true if this Form is using a 'wide screen' layout.

      If the width of this Form is not sufficient to display each FormEntry title and
      contentItem together on a single line, then this property will be false and the
      title (if one is set) will be displayed above the contentItem as if the FormEntry
      fullWidth property was set for all entries in the Form.

      \since 6.33
     */
    readonly property bool wideMode: !__collapsed

    onWidthChanged: layout.relayoutLabels()

    ColumnLayout {
        id: layout
        property real labelWidth: 0
        property real twinImplicitWidth: 0
        onImplicitWidthChanged: relayoutLabels()
        function relayoutLabels() {
            let w = 0;
            for (let entry of children) {
                w = Math.max(w, entry?.__maxTextLabelWidth ?? 0);
            }

            if (root.Forms.FormAlignmentGroup.group) {
                for (let form of root.Forms.FormAlignmentGroup.group.forms) {
                    if (!(form instanceof Form) || !form.visible) {
                        continue;
                    }
                    for (let entry of form.entries) {
                        w = Math.max(w, entry?.__maxTextLabelWidth ?? 0);
                    }
                }
            }

            labelWidth = w;
            for (let entry of children) {
                if ("__assignedWidthForLabels" in entry) {
                    entry.__assignedWidthForLabels = Math.round(w);
                }
            }

            if (root.Forms.FormAlignmentGroup.group) {
                for (let form of root.Forms.FormAlignmentGroup.group.forms) {
                    if (!(form instanceof Form) || !form.visible) {
                        continue;
                    }
                    twinImplicitWidth = Math.max(twinImplicitWidth, form.children[0]?.implicitWidth);
                }
            }

            root.__collapsed = Math.max(implicitWidth, twinImplicitWidth) > root.width;
        }
        anchors {
            top: parent.top
            topMargin: Platform.Units.largeSpacing
            horizontalCenter: parent.horizontalCenter
        }

        width: root.__collapsed
                ? Math.min(implicitWidth, parent.width, Platform.Units.gridUnit * 30)
                : Math.min(Math.max(implicitWidth, twinImplicitWidth), parent.width)
        spacing: Platform.Units.largeSpacing + Platform.Units.smallSpacing
    }

    QtObject {
        id: __internal

        property KC.ScrollablePage scrollablePage: findAncestor(root, (item) => item as KC.ScrollablePage) as KC.ScrollablePage

        function findAncestor(item: Item, predicate: /*function Item => bool*/ var): Item {
            let target = item?.parent
            while (target && !predicate(target)) {
                target = target.parent
            }
            return target ?? null
        }

        function ensureVisible(item: Item): void {
            if (item && __internal.scrollablePage) {
                const itemPosition = scrollablePage.flickable.contentItem.mapFromItem(item, 0, 0)
                __internal.scrollablePage.ensureVisible(item, itemPosition.x - item.x, itemPosition.y - item.y)
            }
        }
    }

    Connections {
        target: root.Window
        enabled: __internal.scrollablePage
        function onActiveFocusItemChanged(): void {
            if (root.Window.activeFocusItem && __internal.findAncestor(root.Window.activeFocusItem, (item) => item === root)) {
                __internal.ensureVisible(root.Window.activeFocusItem)
            }
        }
    }
}

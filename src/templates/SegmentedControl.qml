/*
 *  SPDX-FileCopyrightText: 2026 Marco Martin <notmart@gmail.com>
 *
 *  SPDX-License-Identifier: LGPL-2.0-or-later
 */

import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import QtQuick.Controls as QQC

/*!
  \qmltype SegmentedControl
  \inqmlmodule org.kde.kirigami
  \inherits Control

  \brief A control that shows a series of buttons representing actions.
  If the style allows, they will look joined as a single segmented button.

  Example usage:
  \qml
  Kirigami.SegmentedControl {
      Layout.alignment: Qt.AlignHCenter

      exclusive: true

      Kirigami.Action { text: "One"; checkable: true }
      Kirigami.Action { text: "Two"; checkable: true }
      Kirigami.Action { text: "Three"; checkable: true }
  }
  \endqml

  It's possible to also have a segmented button in the global toolbar:
  \qml
    Kirigami.Page {
        actions: [
            Kirigami.Action { text: "One" },
            Kirigami.Action {
                displayHint: Kirigami.DisplayHint.ShowAsGroup
                autoExclusive: true
                Kirigami.Action { text: "One"; checkable: true }
                Kirigami.Action { text: "Two"; checkable: true }
                Kirigami.Action { text: "Three"; checkable: true }
            }
        ]
        ...
    }
  \endqml

  \since 6.33
 */
T.Control {
    id: root

    /*!
      \brief A list of QML Actions that will be represented as buttons
    */
    default property alias actions: actionGroup.actions

    /*!
      \brief If true all the checkable buttons in the control will be exclusive and only one of them
      will be checked at any time
    */
    property alias exclusive: actionGroup.exclusive

    /*!
      \brief This property holds the currently selected action in an exclusive group, or \b null if there is none or the group is non-exclusive.
    property alias checkedAction: actionGroup.checkedAction
    */
    property alias checkedAction: actionGroup.checkedAction

    /*!
      \brief The default delegate that represents an action
     */
    property Component delegate

    signal triggered(action: T.Action)

    implicitWidth: contentItem.implicitWidth
    implicitHeight: contentItem.implicitHeight

    onActiveFocusChanged: if (activeFocus && ((segmentRepeater.itemAt(0) as Loader).item as Item)) {
        ((segmentRepeater.itemAt(0) as Loader).item as Item).forceActiveFocus(focusReason);
    }

    QQC.ActionGroup {
        id: actionGroup
        exclusive: false
        onTriggered: (action) => root.triggered(action)
    }

    contentItem: RowLayout {
      id: layout
      spacing: root.spacing

        Repeater {
            id: segmentRepeater
            model: root.actions
            delegate: Loader {
                Layout.minimumWidth: item.Layout.minimumWidth
                Layout.preferredWidth: item.Layout.preferredWidth
                Layout.maximumWidth: item.Layout.maximumWidth
                Layout.fillWidth: item.Layout.fillWidth
                required property var modelData
                z: {
                    if (item?.hovered) {
                        return 3;
                    } else if (item?.activeFocus) {
                        return 2;
                    } else if (item?.checked) {
                        return 1;
                    }
                    return 0;
                }
                sourceComponent: modelData?.displayComponent ?? root.delegate
            }
        }
    }
}

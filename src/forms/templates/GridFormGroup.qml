/*
 *  SPDX-FileCopyrightText: 2026 Marco Martin <mart@kde.org>
 *
 *  SPDX-License-Identifier: LGPL-2.0-or-later
 */

import QtQuick
import QtQuick.Controls as QQC
import QtQuick.Layouts
import org.kde.kirigami.platform as Platform
import org.kde.kirigami.controls as KC
import org.kde.kirigami.layouts as KL


/*!
  \qmltype GridFormGroup
  \inqmlmodule org.kde.kirigami.forms

  \brief A container class for related rorm entries. When there is enough horizontal space, it will
  show the entries in a two columns grid.

  Use this group when you want to have controls in two columns, they will be represented as a grid of little cards.
  This element should always be positioned in a Form. It is used to group together
  related form controls, to separate different settings categories.

  A FormGroup should contain only elements of type FormEntry or FormSeparator (or derivates).

  Example usage:
  \qml
  import QtQuick.Controls as QQC
  import org.kde.kirigami as Kirigami

  Kirigami.Form {
    Kirigami.GridFormGroup {
        title: "Theme Options"
        Kirigami.FormEntry {
            title: "Colors"
            contentItem: QQC.CheckBox {
                text: "Dark Theme"
            }
        }
        Kirigami.FormEntry {
            contentItem: QQC.CheckBox {
                text: "High Contrast"
            }
        }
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
        ...
    }
  }
  \endqml
  \sa Form
  \sa FormEntry
  \sa FormGroup
  \since 6.33
*/
FormGroup {
    id: root

    Layout.fillWidth: true

    /*!
      \brief How many columns the grid has in this moment.
     */
    readonly property alias columns: cardsLayout.columns

    /*!
      \brief This property holds the maximum number of columns.

      This layout will never lay out the items in more columns than maximumColumns,
      when there is not enough space it might use less columns

      default: 2
     */
    property alias maximumColumns: cardsLayout.maximumColumns

    default property alias entries: cardsLayout.children

    implicitWidth: Math.max(Platform.Units.gridUnit * 30, layout.implicitWidth - Layout.leftMargin - Layout.rightMargin)
    implicitHeight: layout.implicitHeight

    // Internal
    readonly property real __maxTextLabelWidth: 0
    // Internal
    property alias __assignedWidthForLabels: cardsLayout.__assignedWidthForLabels
    // Internal
    readonly property real __formSpacing: root.parent?.spacing ?? Platform.Units.largeSpacing + Platform.Units.smallSpacing

    KL.HeaderFooterLayout {
        id: layout
        anchors.fill: parent

        property ColumnLayout parentLayout: root.parent as ColumnLayout
        // Assumption: on flat style the background is empty
        readonly property bool isFlat: root.background.children.length === 0

        spacing: Platform.Units.smallSpacing

        header: RowLayout {
            KC.Heading {
                Layout.fillWidth: true
                level: layout.isFlat ? 3 : 5
                leftPadding: layout.isFlat ? 0 : Platform.Units.cornerRadius
                horizontalAlignment: layout.isFlat && toolbar.actions.length === 0 ? Text.AlignHCenter : Text.AlignLeft
                font.weight: Font.DemiBold
                visible: text.length > 0
                text: root.title
            }
            KC.ActionToolBar {
                id: toolBar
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

        contentItem: KC.CardsLayout {
            id: cardsLayout
            property real __assignedWidthForLabels: 0

            function updateSpacersVisibility() {
                for(const entry of children) {
                    if (entry instanceof FormSeparator) {
                        entry.visible = columns === 1;
                    }
                }
            }
            rowSpacing: columns === 1 ? 0 : Platform.Units.mediumSpacing
            columnSpacing: Platform.Units.mediumSpacing
            onChildrenChanged: updateSpacersVisibility()
            onColumnsChanged: updateSpacersVisibility()
        }
    }

    /*!
      \brief Group background Item.

      In the GridFormGroup when there is more than one column a different background for each entry will be drawn.

      Sometimes it might be desiderable to vave groups without a background, such as when groups are inside a small popup dialog.
      in those cases set this property to null.
     */
    property Item background  // TODO: make this a Control? I don't like contentItem being accessible

    Binding {
        when: root.background !== null
        root.background {
            parent: root
            z: -1
            anchors.fill: root.background.parent
            anchors.topMargin: cardsLayout.y
            anchors.leftMargin: layout.anchors.leftMargin
            anchors.rightMargin: layout.anchors.rightMargin
        }
    }
}

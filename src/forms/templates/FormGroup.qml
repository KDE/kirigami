/*
 *  SPDX-FileCopyrightText: 2026 Marco Martin <mart@kde.org>
 *
 *  SPDX-License-Identifier: LGPL-2.0-or-later
 */

import QtQuick
import QtQuick.Templates as T

/*!
  \qmltype FormGroup
  \inqmlmodule org.kde.kirigami.forms

  \brief The container class that identifies a container of related controls in a form.

  This element should always be positioned in a Form. It is used to group together
  related form controls, to separate different settings categories.
  Every form should always have at least one FormGroup.

  A FormGroup should contain only elements of type FormEntry or FormSeparator (or derivates)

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
  \sa Form
  \sa FormEntry
  \since 6.24
*/
Item {
    id: root

    /*!
      \brief Group title.

      If set, a title will be displayed on top of the form section, useful
      for semantically group different settings categories
     */
    property string title

    /*!
      \brief Group background Item.

      Sometimes it might be desiderable to vave groups without a background, such as when groups are inside a small popup dialog.
      in those cases set this property to null.
      */
    property Item background

    /*!
      \brief Actions to be positioned after the title

      A list of actions to be laid out after the title as buttons, usually right-aligned.
      It's intended for a quick toolbar of actions that are global for the
      whole group. It is suggested to never put more than 2-3 actions here.
     */
    property list<T.Action> titleActions
}

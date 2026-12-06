/*
 *  SPDX-FileCopyrightText: 2026 James Graham <james.h.graham@protonmail.com>
 *
 *  SPDX-License-Identifier: LGPL-2.1-only OR LGPL-3.0-only OR LicenseRef-KDE-Accepted-LGPL
 */

import QtQuick
import QtQuick.Templates as T

/*!
  \qmltype TimePicker
  \inqmlmodule org.kde.kirigami
  \brief A control from which a time can be picked.

  By default the picker starts at the current time but this can be changed by setting
  the \c currentTime value.

  \qml
  import QtQuick
  import QtQuick.Controls as QQC2

  import org.kde.kirigami.controls as KC

  QQC2.Dialog {
      padding: Platform.Units.largeSpacing
      standardButtons: QQC2.Dialog.Ok | QQC2.Dialog.Cancel
      onAccepted: doSomething(picker.currentTime)
      KC.TimePicker {
          id: picker
          width: parent.width
      }
  }
  \endqml
 */
T.Control {
    id: root

    /*!
      \brief The current time the picker is at.

      The type is a \c date object where the value shown in the picker is the time
      of the \c date object.

      Defaults to today.
     */
    property date time: new Date()

    /*!
      \brief Whether to show hour and minute labels above the respective text fields.
      */
    property bool showLabels: true

    /*!
     \ brief The font used by the hour and minute labels (if visible).
     */
    property font labelFont
}


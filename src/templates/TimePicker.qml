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
 */
T.Control {
    id: root

    /*!
      \brief The time the picker starts at.

      Defaults to the current time.
     */
    property date initialTime: new Date()

    /*!
      \brief The current time the picker is at.

      The type is a \c date object where the value is the time in the picker
      on the initial day (which defaults to today).
     */
    property date currentTime: initialTime

    /*!
      \brief Whether to show hour and minute labels above the respective text fields.
      */
    property bool showLabels: true
}


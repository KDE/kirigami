/*
 *  SPDX-FileCopyrightText: 2026 James Graham <james.h.graham@protonmail.com>
 *
 *  SPDX-License-Identifier: LGPL-2.1-only OR LGPL-3.0-only OR LicenseRef-KDE-Accepted-LGPL
 */

import QtQuick
import QtQuick.Templates as T

/*!
  \qmltype DatePicker
  \inqmlmodule org.kde.kirigami
  \inherits Control

  \brief A control to display a calendar from which a date can be picked.

  The \c currentDate property holds the currently selected date. This defaults to the
  \c initialDate, which defaults to the current system date. When an item is selected,
  \c currentDate is updated to the selected day.

  What the picker shows depends on the \c currentPeriod:
  \list
  \li Day: The \c DatePicker shows a whole month.
  \li Month: The \c DatePicker shows all the months in year.
  \li Year: The \c DatePicker shows a grid of years.
  \endlist

  \image DatePickerExample.png

  \qml
  import QtQuick
  import QtQuick.Controls as QQC2

  import org.kde.kirigami.controls as KC

  QQC2.Dialog {
      id: datePickerDialog

      standardButtons: QQC2.Dialog.Cancel
      contentItem: Kirigami.DatePicker {
          onClicked: date => { //do something; }
      }
      footer: QQC2.DialogButtonBox {
          QQC2.Button {
              text: i18nc("@action:button", "Select")
              icon.name: "dialog-ok-apply-symbolic"

              onClicked: datePickerDialog.accept()

              QQC2.DialogButtonBox.buttonRole: QQC2.DialogButtonBox.AcceptRole
          }
      }
  }
  \endqml
 */
T.Control {
    id: root

    /*!
      \brief The date shown in the picker when it appears.

      Defaults to the system date.
     */
    property date initialDate: new Date()

    /*!
      \brief The currently selected date in the picker.

      Defaults to the \c initialDate.
     */
    property date currentDate: initialDate

    /*!
      \brief The earliest date the picker can show.

      Defaults to 1st January 1970.
     */
    property date from: new Date(1970, 0, 1)

    /*!
      \brief The latest date the picker can show.

      Defaults to 31st December 2050.
     */
    property date to: new Date(2050, 11, 31)

    /*!
      \brief Whether week numbers should be shown in \c DatePicker::Period::Day mode.
     */
    property bool showWeekNumbers: false

    enum Period {
        Day,
        Month,
        Year
    }

    /*!
      \qmlproperty enumeration DatePicker::Period

      \brief This property holds the current view being shown.

      The view can be:
      \list
      \li DatePicker.Period.Day: The \c DatePicker shows a whole month.
      \li DatePicker.Period.Month: The \c DatePicker shows all the months in year.
      \li DatePicker.Period.Year: The \c DatePicker shows a grid of years.
      \endlist

      \default DatePicker.View.Day
     */
    property int currentPeriod: DatePicker.Period.Day

    /*!
      \brief Increment the \c currentDate by the given \c DatePicker::Period.
     */
    function incrementCurrentDate(period): void {
        let newDate = currentDate;
        switch (period) {
            case DatePicker.Period.Day:
            case DatePicker.Period.Month:
                newDate.setMonth(newDate.getMonth() + 1);
                break;
            case DatePicker.Period.Year:
                newDate.setFullYear(newDate.getFullYear() + 1);
                break;
            default:
                console.warn("incrementCurrentDate called with invalid period.")
        }
        if (newDate > root.to) {
            newDate = root.to;
        }
        currentDate = newDate;
    }

    /*!
      \brief Decrement the \c currentDate by the given \c DatePicker::Period.
     */
    function decrementCurrentDate(period): void {
        let newDate = currentDate;
        switch (period) {
            case DatePicker.Period.Day:
            case DatePicker.Period.Month:
                newDate.setMonth(newDate.getMonth() - 1);
                break;
            case DatePicker.Period.Year:
                newDate.setFullYear(newDate.getFullYear() - 1);
                break;
            default:
                console.warn("incrementCurrentDate called with invalid period.")
        }
        if (newDate < root.from) {
            newDate = root.from;
        }
        currentDate = newDate;
    }

    /*!
      \brief This signal is emitted when any item in the picker is clicked.

      The date is the \c currentDate after the click is resolved, i.e. after
      the date is modified to the clicked day/month/year.
     */
    signal clicked(date: date)
}

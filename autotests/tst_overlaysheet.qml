/*
 *  SPDX-FileCopyrightText: 2023 ivan tkachenko <me@ratijas.tk>
 *
 *  SPDX-License-Identifier: LGPL-2.0-or-later
 */

import QtQuick
import QtQuick.Layouts
import QtTest
import org.kde.kirigami as Kirigami

TestCase {
    id: root

    name: "OverlaySheetTest"
    visible: true
    when: windowShown

    width: 500
    height: 500

    Component {
        id: emptyComponent
        Kirigami.OverlaySheet {}
    }

    Component {
        id: itemContentComponent
        Kirigami.OverlaySheet {
            Rectangle {
                implicitWidth: 100
                implicitHeight: 200
            }
        }
    }

    Component {
        id: viewContentWithImplicitSizeComponent
        Kirigami.OverlaySheet {
            ListView {
                implicitWidth: 100
                implicitHeight: 200
            }
        }
    }

    Component {
        id: viewContentWithPreferredSizeComponent
        Kirigami.OverlaySheet {
            ListView {
                Layout.preferredWidth: 100
                Layout.preferredHeight: 200
            }
        }
    }

    Component {
        id: itemContentWithMixedSizesComponent
        Kirigami.OverlaySheet {
            Rectangle {
                implicitWidth: 100
                implicitHeight: 200

                Layout.preferredWidth: 300
                Layout.preferredHeight: 400
            }
        }
    }

    Component {
        id: viewContentWithMixedSizesComponent
        Kirigami.OverlaySheet {
            ListView {
                implicitWidth: 100
                implicitHeight: 200

                Layout.preferredWidth: 300
                Layout.preferredHeight: 400
            }
        }
    }

    Component {
        id: dynamicContentComponent
        Kirigami.OverlaySheet {
            id: sheet
            property alias contentRect: rect
            title: "Dynamic Sheet"
            Rectangle {
                id: rect
                implicitWidth: 200
                implicitHeight: 100
            }
        }
    }

    Component {
        id: emptyListViewWithFooterComponent
        Kirigami.OverlaySheet {
            id: sheet
            property alias listView: view
            title: "List Sheet"
            footer: Rectangle {
                implicitHeight: 40
            }
            ListView {
                id: view
                model: 0
                delegate: Rectangle {
                    width: ListView.view.width
                    height: 30
                }
            }
        }
    }

    function setupWarningsFilter() {
        // no nullable property access errors or binding loops are allowed
        failOnWarning(/\bnull\b/);
        failOnWarning(/Binding loop/);
    }

    // Note about implicit size comparison: we don't know how much space
    // header+footer+paddings would take, but the sum should be no less than
    // the implicit or preferred size given. And the difference between
    // implicit and preferred size is big enough (200px) that it is unlikely
    // to get an overlap.

    function test_init() {
        setupWarningsFilter();
        {
            const sheet = createTemporaryObject(emptyComponent, null);
            verify(sheet);
            verify(!sheet.parent);
        }
        {
            const sheet = createTemporaryObject(emptyComponent, this);
            verify(sheet);
            compare(sheet.parent, this);
        }
        {
            const sheet = createTemporaryObject(viewContentWithImplicitSizeComponent, this);
            verify(sheet);
            verify(sheet.implicitWidth >= 100);
            verify(sheet.implicitHeight >= 200);
        }
        {
            const sheet = createTemporaryObject(viewContentWithPreferredSizeComponent, this);
            verify(sheet);
            verify(sheet.implicitWidth >= 100);
            verify(sheet.implicitHeight >= 200);
        }
    }

    // Layout.preferred* takes precedence over implicit size
    function test_sizeHintPrecedence() {
        setupWarningsFilter();
        {
            // first, make sure 100x200 sheet's total implicit size is smaller than 300x400
            const sheet = createTemporaryObject(itemContentComponent, this);
            verify(sheet);
            verify(sheet.implicitWidth >= 100 && sheet.implicitWidth < 300);
            verify(sheet.implicitHeight >= 200 && sheet.implicitHeight < 400);
        }
        {
            const sheet = createTemporaryObject(itemContentWithMixedSizesComponent, this);
            verify(sheet);
            verify(sheet.implicitWidth >= 300);
            verify(sheet.implicitHeight >= 400);
        }
        {
            const sheet = createTemporaryObject(viewContentWithMixedSizesComponent, this);
            verify(sheet);
            verify(sheet.implicitWidth >= 300);
            verify(sheet.implicitHeight >= 400);
        }
    }

    function test_acceptedButtons() {
        setupWarningsFilter();
        const sheet = createTemporaryObject(itemContentComponent, this);
        verify(sheet);
        const mouseArea = sheet.contentItem as MouseArea;
        verify(mouseArea);
        compare(mouseArea.acceptedButtons, Qt.AllButtons);
    }

    function test_dynamicContentHeight() {
        setupWarningsFilter();
        const sheet = createTemporaryObject(dynamicContentComponent, this);
        verify(sheet);
        sheet.open();
        waitForRendering(this);

        const initialHeight = sheet.implicitHeight;
        verify(sheet.y >= Math.round(Kirigami.Units.gridUnit * 3));
        verify(sheet.y + sheet.implicitHeight <= height);

        // Growing content height used to trigger an implicitHeight <-> y binding loop
        sheet.contentRect.implicitHeight = 250;
        verify(sheet.implicitHeight > initialHeight);
        verify(sheet.y >= Math.round(Kirigami.Units.gridUnit * 3));
        verify(sheet.y + sheet.implicitHeight <= height);

        // Overflowing parent height should clamp implicitHeight without exceeding parent bounds
        sheet.contentRect.implicitHeight = 1000;
        compare(sheet.y, Math.round(Kirigami.Units.gridUnit * 3));
        compare(sheet.implicitHeight, height - sheet.y);

        // Shrinking content height back should re-center the sheet
        sheet.contentRect.implicitHeight = 100;
        compare(sheet.implicitHeight, initialHeight);
        compare(sheet.y, Math.round(Math.max(Kirigami.Units.gridUnit * 3, height / 2 - sheet.implicitHeight / 2)));
    }

    function test_emptyListViewWithFooter() {
        setupWarningsFilter();
        const sheet = createTemporaryObject(emptyListViewWithFooterComponent, this);
        verify(sheet);
        sheet.open();
        waitForRendering(this);

        compare(sheet.y, Math.round(Kirigami.Units.gridUnit * 3));
        compare(sheet.implicitHeight, height - sheet.y);

        // Populating the ListView should size the sheet to its contentHeight
        sheet.listView.model = 3;
        tryVerify(() => sheet.listView.contentHeight >= 90);
        verify(sheet.implicitHeight >= 90);
        verify(sheet.implicitHeight < height - sheet.y);
        verify(sheet.y + sheet.implicitHeight <= height);
    }
}

import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Basic
import QtQuick.Layouts
import QtQuick.Dialogs


Rectangle {
    id: root
    color: "#ffffff"
    border.color: "#d9dde3"
    border.width: 1
    clip: true

    // Shared view settings object (owned by TreeViewer)
    property QtObject settings: null

    readonly property var layoutKeys: ["rectangular", "slanted", "circular", "radial"]
    readonly property var ladderKeys: ["none", "asc", "desc"]

    function focusSearch() {
        searchField.forceActiveFocus()
        searchField.selectAll()
    }

    function applyColors() {
        root.settings.colorPattern = regexField.text
        root.settings.colorEnabled = regexField.text !== ""
    }
    // Linux: native/fallback ColorDialog is unreadable there, so use the in-app picker.
    // Windows and macOS: the system color dialog.
    readonly property bool useCustomColorPicker: Qt.platform.os === "linux"

    function openBranchColorPicker() {
        if (!root.settings) return
        if (useCustomColorPicker) {
            colorDialog.selectedColor = root.settings.branchColor
            colorDialog.open()
        } else {
            nativeColorDialog.selectedColor = root.settings.branchColor
            nativeColorDialog.open()
        }
    }

    // Helper to build a field-extraction regex automatically for non-regex users
    // Build a regex that captures the Nth field (1-based) when names are split by `delimiter`
    function applyFieldExtraction(delimiter, fieldNumber) {
        var d = delimiter.replace(/[.*+?^${}()|[\]\\\-]/g, '\\$&')
        var idx = Math.max(0, fieldNumber - 1)
        regexField.text = idx === 0
            ? "^([^" + d + "]+)"
            : "^(?:[^" + d + "]+" + d + "){" + idx + "}([^" + d + "]+)"
        root.applyColors()
    }

    // ---------------------------------------------------------- small widgets
    component SectionHeader: Label {
        font.pixelSize: 17
        font.bold: true
        font.family: root.settings ? root.settings.appFontBold : "sans-serif"
        color: "#1c2128"
        Layout.topMargin: 12
    }

    component Caption: Label {
        font.pixelSize: 13
        font.family: root.settings ? root.settings.appFont : "sans-serif"
        color: "#6b7480"
    }

    component ModernCheckBox: CheckBox {
        id: cb
        implicitHeight: 24
        padding: 0
        contentItem: Text {
            text: cb.text
            font.pixelSize: 13
            font.family: root.settings ? root.settings.appFont : "sans-serif"
            color: "#1c2128"
            leftPadding: cb.indicator.width + cb.spacing
            verticalAlignment: Text.AlignVCenter
        }
        indicator: Rectangle {
            implicitWidth: 16; implicitHeight: 16
            x: cb.leftPadding
            y: parent.height / 2 - height / 2
            radius: 3
            color: cb.checked ? "#2f6fed" : "transparent"
            border.color: cb.checked ? "#2f6fed" : "#b9c0c9"
            border.width: 1
            Text {
                text: "✓"; color: "white"; font.pixelSize: 11; font.bold: true
                visible: cb.checked; anchors.centerIn: parent
            }
        }
    }
    component ModernTextField: TextField {
        color: "#1c2128"
        placeholderTextColor: "#6b7480"
        selectionColor: "#2f6fed"
        selectedTextColor: "#ffffff"
    }

    component ModernSlider: Slider {
        id: slider
        implicitHeight: 24
        background: Rectangle {
            x: slider.leftPadding
            y: slider.topPadding + slider.availableHeight / 2 - height / 2
            implicitWidth: 200; implicitHeight: 4
            width: slider.availableWidth; height: implicitHeight
            radius: 2; color: "#e9ecef"
            Rectangle { width: slider.visualPosition * parent.width; height: parent.height; color: "#2f6fed"; radius: 2 }
        }
        handle: Rectangle {
            x: slider.leftPadding + slider.visualPosition * (slider.availableWidth - width)
            y: slider.topPadding + slider.availableHeight / 2 - height / 2
            implicitWidth: 16; implicitHeight: 16; radius: 8
            color: "#ffffff"; border.color: "#2f6fed"; border.width: 2
        }
    }

    component SoftButton: Button {
        id: sb
        property bool primary: false
        font.pixelSize: 12
        font.family: root.settings ? root.settings.appFont : "sans-serif"
        padding: 6
        leftPadding: 10
        rightPadding: 10
        background: Rectangle {
            radius: 5
            color: sb.primary ? (sb.down ? "#2559c4" : "#2f6fed") : (sb.hovered ? "#e3e7ec" : "#eef1f5")
            opacity: sb.enabled ? 1 : 0.5
        }
        contentItem: Text {
            text: sb.text
            font: sb.font
            color: sb.primary ? "white" : "#1c2128"
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            opacity: sb.enabled ? 1 : 0.5
        }
    }

    component SegButton: Button {
        id: seg
        property bool active: false
        property bool leftEdge: true
        font.pixelSize: 12
        font.family: root.settings ? root.settings.appFont : "sans-serif"
        padding: 6; leftPadding: 10; rightPadding: 10
        background: Rectangle {
            color: seg.active ? "#2f6fed" : "#ffffff"
            border.color: seg.active ? "#2f6fed" : "#d9dde3"
            radius: 4
            Rectangle {
                width: 4; height: parent.height
                anchors.right: seg.leftEdge ? parent.right : undefined
                anchors.left: seg.leftEdge ? undefined : parent.left
                color: parent.color
                border.color: parent.border.color
                border.width: 0
            }
        }
        contentItem: Text {
            text: seg.text; font: seg.font
            color: seg.active ? "white" : "#1c2128"
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }
    }

    component ModernComboBox: ComboBox {
        id: cbx
        delegate: ItemDelegate {
            id: dlg
            required property int index
            width: cbx.width
            height: 32
            highlighted: cbx.highlightedIndex === index
            hoverEnabled: cbx.hoverEnabled
            contentItem: Text {
                text: cbx.textAt(dlg.index)
                color: "#1c2128"
                font: cbx.font
                elide: Text.ElideRight
                verticalAlignment: Text.AlignVCenter
            }
            background: Rectangle {
                color: dlg.highlighted ? "#e3ecfd" : "transparent"
            }
        }
    }

    component ChannelRow: RowLayout {
        id: cr
        property string label: ""
        property int value: 0
        signal moved(int v)
        Layout.fillWidth: true
        Label {
            text: cr.label; color: "#6b7480"; font.pixelSize: 12
            font.family: root.settings ? root.settings.appFont : "sans-serif"
            Layout.preferredWidth: 14
        }
        ModernSlider {
            Layout.fillWidth: true
            from: 0; to: 255; stepSize: 1
            value: cr.value
            onMoved: cr.moved(Math.round(value))
        }
        Label {
            text: cr.value; color: "#1c2128"; font.pixelSize: 12
            font.family: root.settings ? root.settings.appFont : "sans-serif"
            Layout.preferredWidth: 28; horizontalAlignment: Text.AlignRight
        }
    }

    // ---------------------------------------------------------------- content
    ScrollView {
        id: scroll
        anchors.fill: parent
        anchors.margins: 14
        clip: true
        contentWidth: availableWidth
        ScrollBar.horizontal.policy: ScrollBar.AlwaysOff

        ColumnLayout {
            width: scroll.availableWidth
            spacing: 10

            // ------------------------------------------------------ LAYOUT
            SectionHeader { text: "Layout"; Layout.topMargin: 0 }
            ModernComboBox {
                Layout.fillWidth: true
                Layout.preferredHeight: 35
                font.family: root.settings ? root.settings.appFont : "sans-serif"
                font.pixelSize: 13
                model: ["Rectangular", "Slanted", "Circular", "Radial (unrooted)"]
                currentIndex: root.settings ? Math.max(0, root.layoutKeys.indexOf(root.settings.layoutType)) : 0
                onActivated: (i) => root.settings.layoutType = root.layoutKeys[i]
            }

            RowLayout {
                Layout.fillWidth: true
                Caption { text: "Branches"; Layout.fillWidth: true }
                Row {
                    spacing: 0
                    SegButton {
                        text: "Phylogram"; leftEdge: true
                        active: root.settings && root.settings.useBranchLengths
                        onClicked: root.settings.useBranchLengths = true
                    }
                    SegButton {
                        text: "Cladogram"; leftEdge: false
                        active: root.settings && !root.settings.useBranchLengths
                        onClicked: root.settings.useBranchLengths = false
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                Caption { text: "Order"; Layout.fillWidth: true }
                ModernComboBox {
                    implicitWidth: 150
                    font.family: root.settings ? root.settings.appFont : "sans-serif"
                    font.pixelSize: 12
                    Layout.preferredHeight: 35
                    model: ["Original", "Ladderize ▲", "Ladderize ▼"]
                    currentIndex: root.settings ? Math.max(0, root.ladderKeys.indexOf(root.settings.ladderize)) : 0
                    onActivated: (i) => root.settings.ladderize = root.ladderKeys[i]
                }
            }

            Rectangle { Layout.fillWidth: true; height: 1; color: "#e9ecef"; Layout.topMargin: 4 }

            // ----------------------------------------------------- DISPLAY
            SectionHeader { text: "Display" }
            GridLayout {
                columns: 2; Layout.fillWidth: true; rowSpacing: 8; columnSpacing: 6
                ModernCheckBox { text: "Tip labels"; checked: root.settings ? root.settings.showTips : true
                               onToggled: root.settings.showTips = checked }
                ModernCheckBox { text: "Align tips"; checked: root.settings ? root.settings.alignTips : false
                               onToggled: root.settings.alignTips = checked }
                ModernCheckBox { text: "Node dots"; checked: root.settings ? root.settings.showNodeDots : false
                               onToggled: root.settings.showNodeDots = checked }
                ModernCheckBox { text: "Scale bar"; checked: root.settings ? root.settings.showScale : true
                               onToggled: root.settings.showScale = checked }
                ModernCheckBox { text: "Support values"; checked: root.settings ? root.settings.showSupport : false
                               onToggled: root.settings.showSupport = checked }
                ModernCheckBox { text: "Branch lengths"; checked: root.settings ? root.settings.showLengths : false
                               onToggled: root.settings.showLengths = checked }
                ModernCheckBox { text: "Compress long branches"; Layout.columnSpan: 2
                               checked: root.settings ? root.settings.breakLongBranches : true
                               onToggled: root.settings.breakLongBranches = checked }
            }

            RowLayout {
                Layout.fillWidth: true
                Caption { text: "Font size"; Layout.fillWidth: true }
                Label {
                    text: root.settings ? Math.round(root.settings.fontSize) : ""
                    font.pixelSize: 13; color: "#1c2128"
                    Layout.preferredWidth: 36; horizontalAlignment: Text.AlignRight
                }
            }
            ModernSlider {
                Layout.fillWidth: true
                from: 6; to: 28; stepSize: 1
                value: root.settings ? root.settings.fontSize : 12
                onMoved: root.settings.fontSize = value
            }

            RowLayout {
                Layout.fillWidth: true
                Caption { text: "Tree font"; Layout.fillWidth: true }
                ModernComboBox {
                    id: fontCombo
                    implicitWidth: 170
                    font.family: root.settings ? root.settings.appFont : "sans-serif"
                    font.pixelSize: 12
                    model: root.settings ? root.settings.fontOptions : []
                    textRole: "label"
                    currentIndex: {
                        if (!root.settings) return 0
                        var o = root.settings.fontOptions
                        for (var i = 0; i < o.length; i++) if (o[i].family === root.settings.treeFont) return i
                        return 0
                    }
                    onActivated: (i) => root.settings.treeFont = root.settings.fontOptions[i].family
                }
            }

            RowLayout {
                Layout.fillWidth: true
                Caption { text: "Line width"; Layout.fillWidth: true }
                Label {
                    text: root.settings ? root.settings.lineWidth.toFixed(2) : ""
                    font.pixelSize: 13; color: "#1c2128"
                    Layout.preferredWidth: 36; horizontalAlignment: Text.AlignRight
                }
            }
            ModernSlider {
                Layout.fillWidth: true
                from: 0.5; to: 5.0; stepSize: 0.25
                value: root.settings ? root.settings.lineWidth : 1.5
                onMoved: root.settings.lineWidth = value
            }

            RowLayout {
                Layout.fillWidth: true
                Caption { text: "Branch color"; Layout.fillWidth: true }
                Rectangle {
                    width: 26; height: 26; radius: 5
                    color: root.settings ? root.settings.branchColor : "#333a44"
                    border.color: "#b9c0c9"
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.openBranchColorPicker()
                    }
                }
            }

            Rectangle { Layout.fillWidth: true; height: 1; color: "#e9ecef"; Layout.topMargin: 4 }

            // ------------------------------------------------------ METADATA
            SectionHeader { text: "Metadata" }
            Caption {
                text: "Import a CSV or TSV table. The column whose values match your tip names becomes the key; every other column can be used for coloring."
                font.pixelSize: 12
                wrapMode: Text.WordWrap
                Layout.fillWidth: true
            }
            RowLayout {
                Layout.fillWidth: true
                spacing: 8
                SoftButton {
                    text: "Import table…"; primary: true
                    Layout.fillWidth: true
                    onClicked: root.settings.importMetadataRequested()
                }
                SoftButton {
                    visible: root.settings && root.settings.metaColumns.length > 0
                    text: "Remove"
                    onClicked: root.settings.clearMetadataRequested()
                }
            }
            Caption {
                visible: root.settings && root.settings.metaSummary !== ""
                text: root.settings ? root.settings.metaSummary : ""
                font.pixelSize: 12
                wrapMode: Text.WordWrap
                Layout.fillWidth: true
            }

            Rectangle { Layout.fillWidth: true; height: 1; color: "#e9ecef"; Layout.topMargin: 4 }

            // ----------------------------------------------------------- COLOR BY
            SectionHeader { text: "Color by" }

            RowLayout {
                Layout.fillWidth: true
                Caption { text: "Source"; Layout.fillWidth: true }
                ModernComboBox {
                    id: sourceCombo
                    implicitWidth: 170
                    Layout.preferredHeight: 35
                    font.family: root.settings ? root.settings.appFont : "sans-serif"
                    font.pixelSize: 12
                    model: root.settings ? ["Tip names"].concat(root.settings.metaColumns) : ["Tip names"]
                    currentIndex: root.settings ? Math.max(0, root.settings.metaColumns.indexOf(root.settings.colorColumn) + 1) : 0
                    onActivated: (i) => root.settings.colorColumn = (i === 0 ? "" : root.settings.metaColumns[i - 1])
                }
            }

            Caption {
                text: root.settings && root.settings.colorColumn !== ""
                      ? "Each distinct value in the column becomes a color. Add a pattern below to use only part of the value."
                      : "Match part of each tip name; every distinct match becomes a color category. A (group) is used if present."
                font.pixelSize: 12
                wrapMode: Text.WordWrap
                Layout.fillWidth: true
            }

            ModernTextField {
                id: regexField
                Layout.fillWidth: true
                font.pixelSize: 12
                font.family: root.settings ? root.settings.appFont : "sans-serif"
                placeholderText: "e.g. (\\d{4})  or  _([A-Za-z]+)_"
                padding: 6
                selectByMouse: true
                onAccepted: root.applyColors()
                background: Rectangle {
                    radius: 4
                    color: "#ffffff"
                    border.color: (root.settings && root.settings.regexError !== "") ? "#dc3545"
                                 : (regexField.activeFocus ? "#2f6fed" : "#d9dde3")
                }
            }

            Label {
                visible: root.settings && root.settings.regexError !== ""
                text: root.settings ? root.settings.regexError : ""
                color: "#dc3545"
                font.pixelSize: 12
                wrapMode: Text.WordWrap
                Layout.fillWidth: true
            }

            // Quick Preset Buttons
            Flow {
                Layout.fillWidth: true
                spacing: 6
                Repeater {
                    model: [
                        { t: "Year", p: "((?:19|20)\\d{2})" },
                        { t: "Date", p: "(\\d{4}-\\d{2}-\\d{2})" },
                        { t: "2nd field", p: "^[^_|]+[_|]([^_|]+)" },
                        { t: "Last field", p: "([^_|]+)$" }
                    ]
                    delegate: SoftButton {
                        required property var modelData
                        text: modelData.t
                        onClicked: { regexField.text = modelData.p; root.applyColors() }
                    }
                }
            }

            // Non-Regex Field Picker Helper Row
            // Field picker: split names by a delimiter and color by the Nth piece
            RowLayout {
                Layout.fillWidth: true
                Layout.topMargin: 4
                Caption { text: "Split names by"; Layout.fillWidth: true }
                ModernComboBox {
                    id: delimCombo
                    implicitWidth: 150
                    Layout.preferredHeight: 35
                    font.family: root.settings ? root.settings.appFont : "sans-serif"
                    font.pixelSize: 12
                    textRole: "t"
                    valueRole: "v"
                    model: [
                        { t: "underscore  _", v: "_" },
                        { t: "pipe  |",       v: "|" },
                        { t: "slash  /",      v: "/" },
                        { t: "dash  -",       v: "-" },
                        { t: "dot  .",        v: "." },
                        { t: "space",         v: " " }
                    ]
                }
            }

            RowLayout {
                Layout.fillWidth: true
                Caption { text: "Field number"; Layout.fillWidth: true }
                SpinBox {
                    id: indexSpinBox
                    implicitWidth: 150
                    Layout.preferredHeight: 35
                    from: 1; to: 20; value: 2
                    editable: true
                    contentItem: TextInput {
                            text: indexSpinBox.textFromValue(indexSpinBox.value, indexSpinBox.locale)
                            color: "#1c2128"
                            horizontalAlignment: Qt.AlignHCenter
                            verticalAlignment: Qt.AlignVCenter
                            readOnly: !indexSpinBox.editable
                            validator: indexSpinBox.validator
                            inputMethodHints: Qt.ImhFormattedNumbersOnly
                        }
                }
            }

            SoftButton {
                text: "Color by this field"
                Layout.fillWidth: true
                onClicked: root.applyFieldExtraction(delimCombo.currentValue, indexSpinBox.value)
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 8
                Layout.topMargin: 4
                SoftButton {
                    text: "Apply"; primary: true
                    Layout.fillWidth: true
                    onClicked: root.applyColors()
                }
                SoftButton {
                    text: "Clear"
                    Layout.fillWidth: true
                    onClicked: {
                        regexField.text = ""
                        root.settings.colorPattern = ""
                        root.settings.colorEnabled = false
                        root.settings.colorColumn = ""
                    }
                }
            }

            ModernCheckBox {
                text: "Color branches of uniform clades"
                checked: root.settings ? root.settings.colorBranches : true
                onToggled: root.settings.colorBranches = checked
            }

            Caption {
                visible: root.settings && (root.settings.colorEnabled || root.settings.colorColumn !== "")
                         && root.settings.regexError === ""
                text: root.settings && root.settings.categoryCount > 0
                    ? root.settings.categoryCount + " categories found"
                    : "Nothing matches — check the pattern or column"
                font.pixelSize: 12
            }

            Rectangle { Layout.fillWidth: true; height: 1; color: "#e9ecef"; Layout.topMargin: 4 }

            // ----------------------------------------------------------- SEARCH
            SectionHeader { text: "Search" }

            RowLayout {
                Layout.fillWidth: true
                ModernTextField {
                    id: searchField
                    Layout.fillWidth: true
                    font.pixelSize: 13
                    font.family: root.settings ? root.settings.appFont : "sans-serif"
                    placeholderText: "Search tip names…  (Ctrl+F)"
                    padding: 6
                    selectByMouse: true
                    onTextChanged: root.settings.searchQuery = text
                    onAccepted: root.settings.findNext()
                    background: Rectangle {
                        radius: 4; color: "#ffffff"
                        border.color: searchField.activeFocus ? "#2f6fed" : "#d9dde3"
                    }
                }
                SoftButton {
                    visible: searchField.text !== ""
                    text: "✕"
                    onClicked: searchField.text = ""
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 12
                ModernCheckBox {
                    text: "Regex"
                    checked: root.settings ? root.settings.searchRegex : false
                    onToggled: root.settings.searchRegex = checked
                }
                ModernCheckBox {
                    text: "Case sensitive"
                    checked: root.settings ? root.settings.searchCase : false
                    onToggled: root.settings.searchCase = checked
                }
            }

            RowLayout {
                Layout.fillWidth: true
                visible: searchField.text !== ""
                Caption {
                    text: root.settings ? (root.settings.matchCount + (root.settings.matchCount === 1 ? " match" : " matches")) : ""
                    Layout.fillWidth: true
                }
                SoftButton { text: "▲"; enabled: root.settings && root.settings.matchCount > 0; onClicked: root.settings.findPrev() }
                SoftButton { text: "▼"; enabled: root.settings && root.settings.matchCount > 0; onClicked: root.settings.findNext() }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 8
                visible: searchField.text !== "" && root.settings && root.settings.matchCount > 0
                SoftButton { text: "Select all"; Layout.fillWidth: true
                             onClicked: root.settings.pickMatches() }
                SoftButton { text: "Copy names"; Layout.fillWidth: true
                             onClicked: root.settings.copyMatches() }
            }

            Item { Layout.preferredHeight: 10 }
        }
    }

    ColorDialog {
        id: nativeColorDialog
        title: "Branch color"
        onAccepted: if (root.settings) root.settings.branchColor = selectedColor
    }

    Dialog {
        id: colorDialog
        property color selectedColor: "#333a44"
        property color working: "#333a44"
        property bool editingHex: false
        title: "Branch color"
        modal: true
        parent: Overlay.overlay
        anchors.centerIn: parent
        width: 320
        padding: 14
        onAboutToShow: {
            working = selectedColor
            hexField.text = working.toString()
        }
        onWorkingChanged: {
            if (!editingHex)
                hexField.text = working.toString()
        }
        onAccepted: {
            selectedColor = working
            if (root.settings) root.settings.branchColor = working
        }

        background: Rectangle { color: "#ffffff"; radius: 8; border.color: "#d9dde3" }
        header: Label {
            text: colorDialog.title
            color: "#1c2128"; font.bold: true; font.pixelSize: 15
            font.family: root.settings ? root.settings.appFontBold : "sans-serif"
            leftPadding: 14; topPadding: 14; rightPadding: 14
        }

        contentItem: ColumnLayout {
            spacing: 12

            Rectangle {
                Layout.fillWidth: true; Layout.preferredHeight: 40
                radius: 6; color: colorDialog.working; border.color: "#b9c0c9"
            }

            Flow {
                Layout.fillWidth: true
                spacing: 6
                Repeater {
                    model: ["#1c2128", "#333a44", "#6b7480", "#d62728", "#ff7f0e", "#e6b800",
                            "#2ca02c", "#17becf", "#2f6fed", "#7b3fe4", "#e377c2", "#8c564b"]
                    delegate: Rectangle {
                        id: swatch
                        required property string modelData
                        width: 24; height: 24; radius: 5
                        color: modelData
                        border.color: colorDialog.working.toString().toLowerCase() === modelData ? "#2f6fed" : "#b9c0c9"
                        border.width: colorDialog.working.toString().toLowerCase() === modelData ? 2 : 1
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: colorDialog.working = swatch.modelData
                        }
                    }
                }
            }

            ChannelRow {
                label: "R"; value: Math.round(colorDialog.working.r * 255)
                onMoved: (v) => colorDialog.working = Qt.rgba(v / 255, colorDialog.working.g, colorDialog.working.b, 1)
            }
            ChannelRow {
                label: "G"; value: Math.round(colorDialog.working.g * 255)
                onMoved: (v) => colorDialog.working = Qt.rgba(colorDialog.working.r, v / 255, colorDialog.working.b, 1)
            }
            ChannelRow {
                label: "B"; value: Math.round(colorDialog.working.b * 255)
                onMoved: (v) => colorDialog.working = Qt.rgba(colorDialog.working.r, colorDialog.working.g, v / 255, 1)
            }

            RowLayout {
                Layout.fillWidth: true
                Label {
                    text: "Hex"; color: "#6b7480"; font.pixelSize: 12
                    font.family: root.settings ? root.settings.appFont : "sans-serif"
                    Layout.preferredWidth: 30
                }
                ModernTextField {
                    id: hexField
                    Layout.fillWidth: true
                    font.pixelSize: 12
                    font.family: root.settings ? root.settings.appFont : "sans-serif"
                    padding: 6
                    selectByMouse: true
                    text: "#333a44"
                    background: Rectangle {
                        radius: 4; color: "#ffffff"
                        border.color: hexField.activeFocus ? "#2f6fed" : "#d9dde3"
                    }
                    onTextEdited: {
                        if (/^#?[0-9a-fA-F]{6}$/.test(text)) {
                            colorDialog.editingHex = true
                            colorDialog.working = text.charAt(0) === "#" ? text : "#" + text
                            colorDialog.editingHex = false
                        }
                    }
                    onEditingFinished: {
                        if (/^#?[0-9a-fA-F]{6}$/.test(text)) {
                            colorDialog.editingHex = true
                            colorDialog.working = text.charAt(0) === "#" ? text : "#" + text
                            colorDialog.editingHex = false
                        }
                        text = colorDialog.working.toString()
                    }
                    onAccepted: colorDialog.accept()
                }
            }
        }

        footer: Item {
            implicitHeight: 52
            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 14
                anchors.rightMargin: 14
                anchors.bottomMargin: 14
                anchors.topMargin: 4
                spacing: 8
                Item { Layout.fillWidth: true }
                SoftButton { text: "Cancel"; onClicked: colorDialog.reject() }
                SoftButton { text: "OK"; primary: true; onClicked: colorDialog.accept() }
            }
        }
    }
}


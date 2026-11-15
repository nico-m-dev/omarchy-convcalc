import QtQuick
import qs.Commons
import qs.Ui

// Bar entry for the Unit Converter. A small glyph that opens the converter
// panel. Left click toggles it. Keeps the open/close/opened contract that
// Bar.findPanelWidget and the shell summon/hide routes expect on a bar-widget
// root, exactly like the built-in clock.
BarWidget {
  id: root
  moduleName: "io.github.nico-m-dev.convcalc"

  // ---- Panel lifecycle contract (Bar.findPanelWidget + shell.summon/hide)
  readonly property bool opened: panelLoader.item ? panelLoader.item.opened === true : false

  function open() {
    if (panelLoader.item) panelLoader.item.open()
  }

  function close() {
    if (panelLoader.item) panelLoader.item.close()
  }

  function togglePanel() {
    if (panelLoader.item) panelLoader.item.toggle()
  }

  // Forwarded so this widget can stand in for the panel as the bar's popout
  // identity: Bar.requestPopout prefers closeForPopoutSwitch over close, and
  // KeyboardPanel reads popoutSwitchClosing back off its owner.
  readonly property bool popoutSwitchClosing: panelLoader.item ? panelLoader.item.popoutSwitchClosing === true : false

  function closeForPopoutSwitch() {
    if (panelLoader.item) panelLoader.item.closeForPopoutSwitch()
  }

  function injectPanel() {
    var target = panelLoader.item
    if (!target) return
    if ("bar" in target) target.bar = root.bar
    if ("settings" in target) target.settings = root.settings
    if ("anchorItem" in target) target.anchorItem = button
    if ("hostWidget" in target) target.hostWidget = root
  }

  // The dot the bar draws under an open widget.
  readonly property real openPanelIndicatorWidth: Math.max(Style.space(10), Math.round(Style.bar.iconSlot * 0.8))
  readonly property real openPanelIndicatorHeight: Math.max(Style.space(10), Math.round(Style.bar.iconSlot * 0.8))

  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  onBarChanged: injectPanel()
  onSettingsChanged: injectPanel()

  Loader {
    id: panelLoader
    active: true
    source: Qt.resolvedUrl("Panel.qml")
    visible: false
    onLoaded: {
      root.injectPanel()
      Qt.callLater(root.injectPanel)
    }
  }

  // ShellIpc, not a bare IpcHandler: it registers with the shell's own IPC
  // registry, so `omarchy-shell <target> …` answers without starting a qs ipc
  // client. The bar's summon/toggle route still goes through findPanelWidget,
  // which picks the focused monitor's copy.
  ShellIpc {
    target: "io.github.nico-m-dev.convcalc"

    function open(): void { root.open() }
    function close(): void { root.close() }
    function show(): void { root.open() }
    function hide(): void { root.close() }
    function toggle(): void { root.togglePanel() }
  }

  WidgetButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    hasVisualContent: true
    tooltipText: "ConvCalc"

    onPressed: function(b) {
      root.togglePanel()
    }

    OpticalGlyph {
      anchors.centerIn: parent
      text: "⇄"
      fontFamily: button.fontFamily
      fontSize: Style.bar.iconFont
      color: button.foreground
    }
  }
}
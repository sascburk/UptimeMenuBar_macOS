import AppKit
import Foundation
import ServiceManagement

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem!
    private var timer: Timer?
    private var loginItemMenuItem: NSMenuItem?

    func applicationDidFinishLaunching(_ notification: Notification) {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)

        if let button = statusItem.button {
            button.title = "--T --h"
            button.font = NSFont.monospacedSystemFont(ofSize: 13, weight: .regular)
            button.toolTip = "Mac Uptime seit letztem Neustart"
        }

        let menu = NSMenu()
        let infoItem = NSMenuItem(title: "Info", action: #selector(showInfo), keyEquivalent: "i")
        infoItem.target = self
        menu.addItem(infoItem)
        menu.addItem(NSMenuItem.separator())
        let loginItem = NSMenuItem(title: "Beim Login starten", action: #selector(toggleLoginAtStartup), keyEquivalent: "")
        loginItem.target = self
        menu.addItem(loginItem)
        menu.addItem(NSMenuItem.separator())
        menu.addItem(NSMenuItem(title: "Beenden", action: #selector(quit), keyEquivalent: "q"))
        statusItem.menu = menu
        loginItemMenuItem = loginItem
        refreshLoginItemState()

        updateUptime()

        // Aktualisiert die Anzeige regelmäßig.
        timer = Timer.scheduledTimer(withTimeInterval: 60, repeats: true) { [weak self] _ in
            self?.updateUptime()
        }
    }

    @objc private func quit() {
        NSApp.terminate(nil)
    }

    @objc private func showInfo() {
        let uptimeSeconds = ProcessInfo.processInfo.systemUptime
        let totalHours = Int(uptimeSeconds) / 3600
        let days = totalHours / 24
        let hours = totalHours % 24

        let alert = NSAlert()
        alert.messageText = "UptimeMenuBar"
        alert.informativeText = "Diese App zeigt die Mac-Uptime in der Menüleiste.\n\nAktuell: \(days)T \(hours)h"
        alert.alertStyle = .informational
        alert.addButton(withTitle: "OK")
        alert.runModal()
    }

    @objc private func toggleLoginAtStartup() {
        let currentlyEnabled = isLoginAtStartupEnabled()
        let nextStateText = currentlyEnabled ? "deaktivieren" : "aktivieren"
        let question = "Autostart wirklich \(nextStateText)?"

        let alert = NSAlert()
        alert.messageText = question
        alert.informativeText = "Die App wird dann beim macOS-Login automatisch gestartet."
        alert.alertStyle = .informational
        alert.addButton(withTitle: "Ja")
        alert.addButton(withTitle: "Nein")

        let response = alert.runModal()
        guard response == .alertFirstButtonReturn else { return }

        do {
            if currentlyEnabled {
                try SMAppService.mainApp.unregister()
            } else {
                try SMAppService.mainApp.register()
            }
            refreshLoginItemState()
        } catch {
            let errorAlert = NSAlert()
            errorAlert.messageText = "Autostart konnte nicht geändert werden"
            errorAlert.informativeText = error.localizedDescription
            errorAlert.alertStyle = .warning
            errorAlert.runModal()
        }
    }

    private func updateUptime() {
        let uptimeSeconds = ProcessInfo.processInfo.systemUptime
        let totalHours = Int(uptimeSeconds) / 3600
        let days = totalHours / 24
        let hours = totalHours % 24
        let compactDisplay = "\(days)T \(hours)h"
        let fullDisplay = "\(days) Tage, \(hours) Stunden"

        statusItem.button?.title = compactDisplay
        statusItem.button?.toolTip = "Uptime seit letztem Neustart: \(fullDisplay)"
    }

    private func refreshLoginItemState() {
        loginItemMenuItem?.state = isLoginAtStartupEnabled() ? .on : .off
    }

    private func isLoginAtStartupEnabled() -> Bool {
        SMAppService.mainApp.status == .enabled
    }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()

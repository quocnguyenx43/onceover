import AppKit

/// The menu bar while a window is open. Without it, Cmd+C, Cmd+V, Cmd+W and Cmd+Q do nothing.
@MainActor
enum MainMenu {
    static func make(target: WindowsController) -> NSMenu {
        let main = NSMenu()
        add(to: main, "Onceover", [
            item("About Onceover", #selector(NSApplication.orderFrontStandardAboutPanel(_:))),
            .separator(),
            item("Settings…", #selector(WindowsController.showSettings), ",", target: target),
            .separator(),
            item("Hide Onceover", #selector(NSApplication.hide(_:)), "h"),
            item("Hide Others", #selector(NSApplication.hideOtherApplications(_:)), "h", [.command, .option]),
            item("Show All", #selector(NSApplication.unhideAllApplications(_:))),
            .separator(),
            item("Quit Onceover", #selector(WindowsController.quit), "q", target: target),
        ])
        add(to: main, "Edit", [
            item("Undo", Selector(("undo:")), "z"),
            item("Redo", Selector(("redo:")), "z", [.command, .shift]),
            .separator(),
            item("Cut", #selector(NSText.cut(_:)), "x"),
            item("Copy", #selector(NSText.copy(_:)), "c"),
            item("Paste", #selector(NSText.paste(_:)), "v"),
            item("Select All", #selector(NSText.selectAll(_:)), "a"),
        ])
        NSApp.windowsMenu = add(to: main, "Window", [
            item("Close", #selector(NSWindow.performClose(_:)), "w"),
            item("Minimize", #selector(NSWindow.performMiniaturize(_:)), "m"),
            item("Zoom", #selector(NSWindow.performZoom(_:))),
            .separator(),
            item("Stats", #selector(WindowsController.showStats), "1", target: target),
            item("Words", #selector(WindowsController.showWords), "2", target: target),
        ])
        return main
    }

    @discardableResult
    private static func add(to main: NSMenu, _ title: String, _ items: [NSMenuItem]) -> NSMenu {
        let menu = NSMenu(title: title), holder = NSMenuItem()
        menu.items = items
        holder.submenu = menu
        main.addItem(holder)
        return menu
    }

    private static func item(_ title: String, _ action: Selector, _ key: String = "", _ modifiers: NSEvent.ModifierFlags = .command, target: AnyObject? = nil) -> NSMenuItem {
        let item = NSMenuItem(title: title, action: action, keyEquivalent: key)
        item.keyEquivalentModifierMask = modifiers
        item.target = target
        return item
    }
}

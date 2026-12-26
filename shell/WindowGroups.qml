import QtQuick

QtObject {
    id: groups
    required property Hub hub
    property var clients: []
    function normalize(value) {
        return (value || "").toLowerCase().replace(/\.desktop$/, "")
    }
    // Prefer exact IDs and StartupWMClass over ambiguous display names.
    readonly property var catalog: {
        const index = new Map()
        for (const field of ["id", "startupClass", "shortId", "name"]) {
            for (const app of hub.apps) {
                let key = field==="shortId" ? normalize(app.id).split(".").pop() : normalize(app[field])
                if (key && !index.has(key)) index.set(key, app.id)
            }
        }
        return index
    }
    // Avoid rebuilding groups on each unrelated system metrics update.
    readonly property string browser:hub.data.defaultBrowser || ""
    readonly property string files:hub.data.defaultFiles || ""
    readonly property string editor:hub.data.defaultEditor || ""
    readonly property var aliases: {
        const result = new Map()
        const defaults = {":browser":browser, ":files":files,
                          ":code":editor, ":term":"kitty", ":media":hub.cfg.steam?"steam":""}
        for (const id of hub.dockItems) {
            const app = catalog.get(normalize(defaults[id]))
            if (app && !hub.dockItems.includes(app)) result.set(app, id)
        }
        return result
    }
    readonly property var byId: {
        const result = new Map()
        for (const client of clients) {
            if (!client) continue
            const key = normalize(client.appId || client.parent?.appId)
            const app = catalog.get(key)
            const id = aliases.get(app) || app || ":window:" + key
            if (!result.has(id)) result.set(id, [])
            result.get(id).push(client)
        }
        return result
    }
    function windows(id) { return byId.get(id) || [] }
    function focus(client) {
        if (!client || !clients.includes(client)) return
        if (client.minimized) client.minimized=false
        client.activate()
    }
    function next(id) {
        const list = windows(id)
        if (!list.length) { hub.launch(id); return }
        const current = list.findIndex(w=>w.activated)
        focus(list[(current+1)%list.length])
    }
    function closeOne(id) {
        const list = windows(id)
        const target = list.find(w=>w.activated) || list[0]
        if (target) target.close()
    }
    function newWindow(id) {
        const app = hub.entry(id) || hub.entry(Array.from(aliases.keys()).find(key=>aliases.get(key)===id))
        const action = app?.actions?.find(a=>/^(new[-_]?window|window-new)$/i.test(a.id))
        if (action) action.execute()
        else hub.launch(id)
    }
}

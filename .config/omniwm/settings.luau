--!strict
local settings: OmniWMSettings = {
    general = {
        ipcEnabled = true,
        defaultLayoutType = "dwindle",
    },
    hotkeys = {},
    gaps = {
        size = 20,
        outer = { left = 5, right = 5, top = 50, bottom = 0 },
    },
    borders = {
        enabled = true,
        width = 5.0,
    },
    workspaceBar = { enabled = false },
    workspaces = {
        { id = "A3F5DB39-4A18-4C13-BBA8-AF05EC940B84", name = "1", layoutType = "default", monitorAssignment = { type = "main" } },
        { id = "AC1E1D9A-BB5A-4040-A6A5-18C0AC11C75C", name = "2", layoutType = "default", monitorAssignment = { type = "main" } },
        { id = "FCB9608B-9E04-48F4-B92D-E73CCA644550", name = "3", layoutType = "default", monitorAssignment = { type = "main" } },
        { id = "17E7868F-8091-45EA-B60A-0232C7EDCB1A", name = "4", layoutType = "default", monitorAssignment = { type = "main" } },
        { id = "6A8C2DCC-4E5A-418D-A748-452BC18F70AA", name = "5", layoutType = "default", monitorAssignment = { type = "main" } },
        { id = "D294EA52-B2AB-4C16-B13D-72A0A53FED89", name = "6", layoutType = "default", monitorAssignment = { type = "secondary" } },
        { id = "99A455B4-F4DB-4D55-9122-F873BF3E4B66", name = "7", layoutType = "default", monitorAssignment = { type = "secondary" } },
        { id = "A3A1F840-5283-4B59-ADCB-80068267D3B5", name = "8", layoutType = "default", monitorAssignment = { type = "secondary" } },
        { id = "D82BDD0C-9E1E-4C72-B0C9-AFA7ABFD516A", name = "9", layoutType = "default", monitorAssignment = { type = "secondary" } },
        { id = "65E4F10F-346D-481D-8144-43185C82A13E", name = "10", displayName = "b", layoutType = "default", monitorAssignment = { type = "main" } },
    },
    appRules = {
        { bundleId = "com.mitchellh.ghostty", layout = "tile", assignToWorkspace = "1", assignToWorkspaceForAllWindows = true },
        { bundleId = "com.brave.Browser", assignToWorkspace = "2", assignToWorkspaceForAllWindows = true },
        { bundleId = "com.apple.Safari", assignToWorkspace = "2", assignToWorkspaceForAllWindows = true },
        { bundleId = "com.google.Chrome", assignToWorkspace = "2", assignToWorkspaceForAllWindows = true },
        { bundleId = "md.obsidian", assignToWorkspace = "3", assignToWorkspaceForAllWindows = true },
        { bundleId = "com.bambulab.bambu-studio", assignToWorkspace = "4", assignToWorkspaceForAllWindows = true },
        { bundleId = "com.carriez.rustdesk", assignToWorkspace = "8", assignToWorkspaceForAllWindows = true },
        { bundleId = "org.freecad.FreeCAD", assignToWorkspace = "5", assignToWorkspaceForAllWindows = true },
        { bundleId = "com.autodesk.fusion360", layout = "float", assignToWorkspace = "5", assignToWorkspaceForAllWindows = true },
        { bundleId = "com.apple.finder", assignToWorkspace = "9", assignToWorkspaceForAllWindows = true },
        { bundleId = "com.bitwarden.desktop", assignToWorkspace = "10", assignToWorkspaceForAllWindows = true },
        { bundleId = "com.edovia.screens.5", assignToWorkspace = "8", assignToWorkspaceForAllWindows = true },
        {
            assignToWorkspace = "1",
            assignToWorkspaceForAllWindows = true,
            bundleId = "com.superlogical.rex",
            id = "4F3D1BF0-167E-45ED-A59E-EDBE1E21C5E5",
        },
    },
    statusBar = {
        enabled = true,
    },
    statusMenu = {
        hiddenControls = {
        },
    },
}
return settings

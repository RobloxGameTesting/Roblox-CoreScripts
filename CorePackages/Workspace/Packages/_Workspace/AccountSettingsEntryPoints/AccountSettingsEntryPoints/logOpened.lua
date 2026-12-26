local parent = script.Parent

local AccountSettingsPage = require(parent.AccountSettingsPage)

local v = {
	eventName = "AccountSettingsEntryPointOpened",
	backends = { "RobloxTelemetryCounter" },
	lastUpdated = { 2026, 12, 10 },
	description = "An account settings page opened from AccountSettingsEntryPoints.openAccountSettings, by calling surface (surface_key), page and presentation (Webview, QrCode or ExternalBrowser).",
}

local function logOpened(page, value: string?, presentation: string, p)
	(p or game:GetService("TelemetryService")):LogCounter(v, {
		customFields = {
			surface_key = if type(value) == "string" and value ~= "" then value else "None",
			page = page,
			presentation = presentation,
		},
	})
end

return logOpened
local Settings = script:FindFirstAncestor("Settings")

local Flags = require(Settings.Flags)
local FFlagRefactorInExpSettingsInDevelopment = Flags.FFlagRefactorInExpSettingsInDevelopment

local integrations = Settings.Integrations

local IntegrationsSettings
if FFlagRefactorInExpSettingsInDevelopment then
	IntegrationsSettings = require(integrations.Settings)
end
local Constants = require(integrations.Constants)
local Utils = require(integrations.Utils)

return {
	Settings = IntegrationsSettings,
	Constants = Constants,
	Utils = Utils,
}
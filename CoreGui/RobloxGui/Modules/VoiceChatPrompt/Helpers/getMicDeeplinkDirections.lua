local CorePackages = game:GetService("CorePackages")

local RobloxTranslator = require(CorePackages.Workspace.Packages.RobloxTranslator)

local formatted = RobloxTranslator:FormatByKey("Feature.SettingsHub.Prompt.AndroidWithDeeplink")
local formatted2 = RobloxTranslator:FormatByKey("Feature.SettingsHub.Prompt.WindowsWithDeeplink")
local formatted3 = RobloxTranslator:FormatByKey("Feature.SettingsHub.Prompt.AndroidWithoutDeeplink")
local formatted4 = RobloxTranslator:FormatByKey("Feature.SettingsHub.Prompt.WindowsWithoutDeeplink")

return function(flag: boolean, object)
	local platform = object:GetPlatform()
	if platform == Enum.Platform.Android then
		return if flag then formatted else formatted3
	end

	if platform == Enum.Platform.Windows then
		return if flag then formatted2 else formatted4
	end
	return nil
end
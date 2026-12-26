local CorePackages = game:GetService("CorePackages")

local RobloxTranslator = require(CorePackages.Workspace.Packages.RobloxTranslator)

local formatted = RobloxTranslator:FormatByKey("Feature.SettingsHub.Prompt.RestartOnMicAccessChange")

return function(object)
	local platform = object:GetPlatform()
	return if platform == Enum.Platform.Android then "<b>" .. formatted .. "</b>" else nil
end
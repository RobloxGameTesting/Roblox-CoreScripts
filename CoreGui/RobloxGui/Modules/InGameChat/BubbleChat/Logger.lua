local CorePackages = game:GetService("CorePackages")
local CoreLogger = require(CorePackages.Workspace.Packages.CoreScriptsInitializer).CoreLogger
local result = CoreLogger:new("BubbleChatLogger")

return function(p)
	return result:new(p)
end
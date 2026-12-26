local AppStartup = script:FindFirstAncestor("AppStartup")
local parent = AppStartup.Parent
local makeActionCreator = require(parent.Rodux).makeActionCreator
local Enums = require(AppStartup.Enums)

return makeActionCreator(script.Name, function(launchContext)
	return { launchContext = launchContext }
end)
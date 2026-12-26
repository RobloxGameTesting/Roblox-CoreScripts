local CorePackages = game:GetService("CorePackages")

local FFlagEnablePioneerIGMAccountSection = require(script.Parent.FFlagEnablePioneerIGMAccountSection)
local isPioneerLaunch = require(CorePackages.Workspace.Packages.PioneerUtils).isPioneerLaunch

return function(callback)
	return FFlagEnablePioneerIGMAccountSection and (callback or isPioneerLaunch)()
end
local CorePackages = game:GetService("CorePackages")
local Roact = require(CorePackages.Packages.Roact)

local UIBlox = require(CorePackages.Packages.UIBlox)
UIBlox.init(require(CorePackages.Workspace.Packages.RobloxAppUIBloxConfig))

Roact.setGlobalConfig({
	elementTracing = true,
	propValidation = true,
})

return {
	roact = Roact,
	mapStory = function(props)
		return function(props2)
			return Roact.createElement(props, props2)
		end
	end,
}
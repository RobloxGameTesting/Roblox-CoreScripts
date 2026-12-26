local CorePackages = game:GetService("CorePackages")

local parent = script.Parent
local ScreenList = require(parent.ScreenList)

return function(options, p)
	options = options or {}

	return {
		ScreenList = ScreenList(options.ScreenList, p),
	}
end
local CorePackages = game:GetService("CorePackages")

local makeActionCreator = require(CorePackages.Packages.Rodux).makeActionCreator

return makeActionCreator("SET_INPUT_TYPE", function(inputType)
	return { inputType = inputType }
end)
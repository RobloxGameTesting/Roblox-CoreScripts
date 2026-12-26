local CorePackages = game:GetService("CorePackages")

local makeActionCreator = require(CorePackages.Packages.Rodux).makeActionCreator

return makeActionCreator(script.Name, function(toastTitle, toastSubtitle)
	return {
		toastTitle = toastTitle,
		toastSubtitle = toastSubtitle,
	}
end)
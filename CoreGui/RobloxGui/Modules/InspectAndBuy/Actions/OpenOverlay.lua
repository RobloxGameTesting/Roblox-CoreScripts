local CorePackages = game:GetService("CorePackages")
local makeActionCreator = require(CorePackages.Packages.Rodux).makeActionCreator

return makeActionCreator(script.Name, function(overlay, overlayProps)
	return {
		overlay = overlay,
		overlayProps = overlayProps,
	}
end)
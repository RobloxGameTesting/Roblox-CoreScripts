local CorePackages = game:GetService("CorePackages")

local makeActionCreator = require(CorePackages.Packages.Rodux).makeActionCreator

return makeActionCreator("SET_LOCALE_ID", function(newLocaleId)
	return { newLocaleId = newLocaleId }
end)
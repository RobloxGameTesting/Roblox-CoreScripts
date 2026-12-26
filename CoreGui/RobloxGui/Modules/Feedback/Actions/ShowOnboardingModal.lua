local CorePackages = game:GetService("CorePackages")

local makeActionCreator = require(CorePackages.Packages.Rodux).makeActionCreator

return makeActionCreator(script.Name, function(onboardingModalVisible)
	return { onboardingModalVisible = onboardingModalVisible }
end)
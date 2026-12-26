local parent = script:FindFirstAncestor("AppStartup").Parent
local AppPage = require(parent.RobloxAppEnums).AppPage

local function navigateWithPlatformAccount(flag: boolean, callback)
	if flag then
		callback(AppPage.SingleSignOnContainer)
	else
		callback(AppPage.Startup)
	end
end

return navigateWithPlatformAccount
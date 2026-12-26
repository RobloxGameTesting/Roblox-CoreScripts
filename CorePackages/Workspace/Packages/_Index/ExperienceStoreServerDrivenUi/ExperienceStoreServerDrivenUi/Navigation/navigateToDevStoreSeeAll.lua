local ExperienceStoreServerDrivenUi = script:FindFirstAncestor("ExperienceStoreServerDrivenUi")
local parent = ExperienceStoreServerDrivenUi.Parent

local AppPage = require(parent.RobloxAppEnums).AppPage
local SharedFlags = require(parent.SharedFlags)
local FFlagLuaAppDevStoreSeeAllForceRefreshOnNavigate = SharedFlags.FFlagLuaAppDevStoreSeeAllForceRefreshOnNavigate
local SduiSharedUtilities = require(parent.SduiSharedUtilities)
local SduiLoadTimer = SduiSharedUtilities.SduiLoadTimer
local fetchDevStoreSeeAllPageIfNeeded = require(ExperienceStoreServerDrivenUi.Api.fetchDevStoreSeeAllPageIfNeeded)

local function navigateToDevStoreSeeAll(p, universeId: string)
	local loadTimer = SduiLoadTimer.createLoadTimer(AppPage.DevStoreSeeAll)
	loadTimer.start("navigate")
	local v = if FFlagLuaAppDevStoreSeeAllForceRefreshOnNavigate then true else nil
	local url = fetchDevStoreSeeAllPageIfNeeded(universeId, loadTimer, v)

	p.navigate(AppPage.DevStoreSeeAll, {
		universeId = universeId,
		pageTimer = loadTimer,
		url = url,
	})
end

return navigateToDevStoreSeeAll
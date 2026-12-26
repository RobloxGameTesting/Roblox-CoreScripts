local GameDetail = script:FindFirstAncestor("GameDetail")
local parent = GameDetail.Parent

local AppPage = require(parent.RobloxAppEnums).AppPage
local NavigationRodux = require(parent.NavigationRodux)
local SessionType = require(parent.RobloxAppSessionization).SessionType
local hasPageInCurrentRoute = require(parent.DiscoveryRouting).hasPageInCurrentRoute

local function removeGameDetailSessionIfDeparted(object, p)
	if not object or not p then
		return
	end
	local pageInCurrentRoute = hasPageInCurrentRoute(p, AppPage.GameDetail, true)
		or hasPageInCurrentRoute(p, AppPage.ExperienceDetail, true)
	if not pageInCurrentRoute then
		object:RemoveSession(SessionType.StructuralIdentifier.GameDetailSource)
	end
end

return removeGameDetailSessionIfDeparted
local FlyoutSidePanel = script:FindFirstAncestor("FlyoutSidePanel")
local parent = FlyoutSidePanel.Parent

local React = require(parent.React)
local useDrawerVisible = require(parent.Drawer).Hooks.useDrawerVisible
local useRoactService = require(parent.RobloxAppHooks).useRoactService
local AppSessionService = require(parent.RoactServiceTags).AppSessionService
local SessionType = require(parent.RobloxAppSessionization).SessionType

local Level2b = SessionType.StructuralIdentifier.Level2b

local function setFlyoutSession(roactService) -- 2 equivalent calls inferred from this helper
	if roactService:SessionExists(Level2b) and not roactService:SessionExists("flyout") then
		roactService:SetSession(Level2b, "flyout", "Flyout")
	end
end

local function removeFlyoutSession(roactService) -- 2 equivalent calls inferred from this helper
	if roactService:SessionExists("flyout") then
		roactService:RemoveSession("flyout")
	end
end

local function useFlyoutSessionTracking()
	local drawerVisible = useDrawerVisible()
	local roactService = useRoactService(AppSessionService)

	React.useLayoutEffect(function()
		if roactService == nil then
			return
		end

		local roactService2 = roactService

		if not drawerVisible then
			removeFlyoutSession(roactService2) -- inferred equivalent call
			return
		end
		setFlyoutSession(roactService2) -- inferred equivalent call

		local sessionChangedSignalConnection
		if typeof(roactService2) ~= "Instance" and roactService2.SessionChangedSignal ~= nil then
			sessionChangedSignalConnection = roactService2.SessionChangedSignal:connect(function(kind)
				if kind ~= "flyout" then
					setFlyoutSession(roactService2) -- inferred equivalent call
				end
			end)
		end

		return function()
			if sessionChangedSignalConnection ~= nil then
				sessionChangedSignalConnection:disconnect()
			end
			removeFlyoutSession(roactService2) -- inferred equivalent call
		end
	end, { drawerVisible, roactService })
end

return useFlyoutSessionTracking
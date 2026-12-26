local UiShellEvents = script:FindFirstAncestor("UiShellEvents")
local parent = UiShellEvents.Parent
local React = require(parent.React)
local useNavigation = require(parent.Navigation).useNavigation
local useCurrentCamera = require(parent.RobloxAppHooks).useCurrentCamera
local useDeviceOrientation = require(parent.RobloxAppHooks).useDeviceOrientation
local getCurrentRouteState = require(parent.Navigation).getCurrentRouteState
local RobloxAppEnums = require(parent.RobloxAppEnums)
local orientationChangedEvent = require(UiShellEvents.Analytics.orientationChangedEvent)

local defineFastFlag = game:DefineFastFlag("LogSessionOnOrientationChange", false)
local SessionService = if defineFastFlag then game:GetService("SessionService") else nil

local experienceOrientations = {
	[Enum.ScreenOrientation.LandscapeLeft] = "LandscapeLeft",
	[Enum.ScreenOrientation.LandscapeRight] = "LandscapeRight",
	[Enum.ScreenOrientation.LandscapeSensor] = "LandscapeSensor",
	[Enum.ScreenOrientation.Portrait] = "Portrait",
	[Enum.ScreenOrientation.Sensor] = "Sensor",
}

local function round(value: number): number -- 2 equivalent calls inferred from this helper
	return math.floor(value or 0.5)
end

local function useLogOrientationChanged(p, key, p2: string?)
	local navigation = useNavigation()
	local currentCamera = useCurrentCamera()
	local deviceOrientation = useDeviceOrientation()

	local currentRouteState = getCurrentRouteState(navigation) or {}
	local page = p2 or currentRouteState.name
	local experienceOrientation = experienceOrientations[key]

	React.useEffect(function()
		local gameId = tostring(game.GameId)
		local text = gameId == "0" and "app" or "experience"

		if deviceOrientation or experienceOrientation then
			local level2a
			local level2b
			local sessionServiceLevel2a
			local sessionServiceLevel2b

			if defineFastFlag and SessionService then
				if SessionService:SessionExists("level2a") then
					level2a = SessionService:GetSessionID("level2a")
					sessionServiceLevel2a = SessionService:GetSessionTag("level2a")
				end
				if SessionService:SessionExists("level2b") then
					level2b = SessionService:GetSessionID("level2b")
					sessionServiceLevel2b = SessionService:GetSessionTag("level2b")
				end
			end

			orientationChangedEvent(p, text, {
				deviceOrientation = deviceOrientation,
				experienceOrientation = experienceOrientation,
				page = page,
				viewportX = round(currentCamera.ViewportSize.X), -- inferred equivalent call
				viewportY = round(currentCamera.ViewportSize.Y), -- inferred equivalent call
				universeId = gameId,
				l2a_session_id = level2a,
				l2b_session_id = level2b,
				l2a_session_tag = sessionServiceLevel2a,
				l2b_session_tag = sessionServiceLevel2b,
			})
		end
	end, { p, deviceOrientation, experienceOrientation })
end

return useLogOrientationChanged
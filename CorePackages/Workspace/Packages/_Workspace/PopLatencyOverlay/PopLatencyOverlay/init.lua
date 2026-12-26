local parent = script.Parent
local React = require(parent.React)
local Players = game:GetService("Players")
local ContentProvider = game:GetService("ContentProvider")
local HttpRbxApiService = game:GetService("HttpRbxApiService")
local HttpService = game:GetService("HttpService")

local GameplayOverlay = require(script.GameplayOverlay)
local Overlay = require(script.Overlay)
local fetchAdminStatus = require(script.fetchAdminStatus)
local observeAdminStatus = require(script.observeAdminStatus)

local function isUserAdmin(p)
	return fetchAdminStatus(p, HttpRbxApiService, HttpService, ContentProvider.BaseUrl)
end

local function PopLatencyOverlay(props)
	return React.createElement(
		"ScreenGui",
		{ Name = "PopLatencyOverlay", IgnoreGuiInset = true, ResetOnSpawn = false, DisplayOrder = 1000 },
		React.createElement(Overlay, props)
	)
end

local function useAdminAuthorization()
	local state, setState = React.useState(0)
	local ref = React.useRef(nil)

	React.useEffect(function()
		local current, fn = observeAdminStatus(Players, isUserAdmin, function()
			setState(function(x)
				return x + 1
			end)
		end)
		ref.current = current

		return function()
			ref.current = nil
			fn()
		end
	end, {})

	local callback = React.useCallback(function()
		local current = ref.current
		return current ~= nil and current()
	end, {})

	return callback, state
end

local function AdminPopLatencyOverlay(_)
	local authorizeToggle, authorizationVersion = useAdminAuthorization()
	return React.createElement(PopLatencyOverlay, {
		authorizationVersion = authorizationVersion,
		authorizeToggle = authorizeToggle,
		deferServiceUntilToggle = true,
		failClosedOnProbeCheck = true,
	})
end

local function GameplayPopLatencyOverlay(props)
	return React.createElement(
		"ScreenGui",
		{ Name = "GameplayPopLatencyOverlay", ResetOnSpawn = false, DisplayOrder = 1000 },
		React.createElement(GameplayOverlay, props)
	)
end

local function AdminGameplayPopLatencyOverlay(props)
	local authorizeToggle, authorizationVersion = useAdminAuthorization()
	return React.createElement(GameplayPopLatencyOverlay, {
		experienceService = props.experienceService,
		authorizationVersion = authorizationVersion,
		authorizeToggle = authorizeToggle,
	})
end

return {
	["jest.config"] = script["jest.config"],
	adminOnly = AdminPopLatencyOverlay,
	default = PopLatencyOverlay,
	gameplay = GameplayPopLatencyOverlay,
	gameplayAdminOnly = AdminGameplayPopLatencyOverlay,
}
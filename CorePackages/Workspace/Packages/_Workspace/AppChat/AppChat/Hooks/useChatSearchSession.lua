local HttpService = game:GetService("HttpService")

local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Cryo = require(parent.Cryo)
local React = require(parent.React)

local ChatActiveFilter = require(AppChat.Analytics.Enums.ChatActiveFilter)
local ChatLandingTelemetryEvents = require(AppChat.Components.ChatLanding.ChatLandingTelemetryEvents)
local ChatLandingTelemetryLayer = require(AppChat.Telemetry.Layers.ChatLandingTelemetryLayer)
local ChatLandingTelemetryState = require(AppChat.Contexts.TelemetryState.ChatLandingTelemetryState)
local useTelemetry = require(AppChat.Telemetry.useTelemetry)

local function useChatSearchSession(flag: boolean, flag2: boolean)
	local mergeState = ChatLandingTelemetryState.useMergeState()
	local telemetry = useTelemetry(ChatLandingTelemetryLayer.Context)
	local ref = React.useRef(nil)
	local ref2 = React.useRef(nil)

	local ref3 = React.useRef(telemetry.emit)
	ref3.current = telemetry.emit

	local callback = React.useCallback(function()
		if ref.current == nil then
			return
		end
		ref.current = nil
		mergeState({ searchSessionId = Cryo.None, activeFilters = Cryo.None })
	end, { mergeState })

	if flag and ref.current == nil then
		ref.current = HttpService:GenerateGUID(false)

		mergeState({
			searchSessionId = ref.current,
			activeFilters = {
				if flag2 then ChatActiveFilter.SearchServer else ChatActiveFilter.SearchClient,
			},
		})
	elseif not flag then
		callback()
	end

	React.useEffect(function()
		if not flag then
			return
		end

		local current = ref.current
		if current == nil or ref2.current == current then
			return
		end
		ref2.current = current
		ref3.current(ChatLandingTelemetryEvents.SearchStarted, {})
	end, { flag, flag2, mergeState, callback })

	React.useEffect(function()
		return callback
	end, {})
end

return useChatSearchSession
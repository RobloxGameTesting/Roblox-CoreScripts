local AvatarExperienceProfilePictureEditor = script:FindFirstAncestor("AvatarExperienceProfilePictureEditor")
local parent = AvatarExperienceProfilePictureEditor.Parent
local React = require(parent.React)
local HttpRequest = require(parent.HttpRequest)
local ProfilePlatformCommon = require(parent.ProfilePlatformCommon)
local SignalsReact = require(parent.SignalsReact)
local FFlagRobloxSubscriptionOnboardingSheet = require(parent.SharedFlags).FFlagRobloxSubscriptionOnboardingSheet
local Constants = require(AvatarExperienceProfilePictureEditor.Constants)
local parseCloseupCameraConfig = require(AvatarExperienceProfilePictureEditor.Shared.parseCloseupCameraConfig)
local Enums = require(AvatarExperienceProfilePictureEditor.Common.Enums)
local userAvatarConfigurationsApi = require(AvatarExperienceProfilePictureEditor.Api.userAvatarConfigurationsApi)
local userAvatarConfigurationsCache = require(AvatarExperienceProfilePictureEditor.Api.userAvatarConfigurationsCache)

local ProfileRefreshSignal = ProfilePlatformCommon.Signals.ProfileRefreshSignal
local useSignalState = SignalsReact.useSignalState

local v = {
	distanceScale = Constants.DefaultDistanceScale,
	yRotDeg = Constants.DefaultYRotDeg,
	fieldOfViewDeg = Constants.DefaultFieldOfViewDeg,
	emoteAssetId = nil,
}

local config = HttpRequest.config({
	requestFunction = function(p: string, p2, p3)
		return HttpRequest.requestFunctions.RequestInternal(p, p2, p3)
	end,
})

local function useUserAvatarConfigurations(current: string?, userId)
	local flag = not userId or userId.listenToProfileRefreshSignal ~= false

	local types = if userId then userId.selectionTypes else userAvatarConfigurationsApi.DEFAULT_SELECTION_TYPES

	local current2 = useSignalState(ProfileRefreshSignal.getProfileRefreshSignal)
	local current3, setCurrent = React.useState(0)
	local ref = React.useRef(0)

	React.useEffect(function()
		if not flag then
			return
		end
		if current2 > ref.current then
			ref.current = current2
			setCurrent(function(x)
				return x + 1
			end)
		end
	end, { flag, current2 })

	local state, setState = React.useState(v)
	local state2, setState2 = React.useState(nil)
	local state3, setState3 = React.useState(true)
	local state4, fn

	if FFlagRobloxSubscriptionOnboardingSheet then
		state4, fn = React.useState(false)
	else
		state4 = false
		fn = function(_) end
	end
	local ref2 = React.useRef(false)
	local ref3 = React.useRef(nil)
	local ref4 = React.useRef(current3)

	React.useEffect(function()
		local flag = false

		if current == nil then
			ref2.current = false
			ref3.current = nil
			ref4.current = current3
			setState(v)
			setState2(nil)
			fn(false)
			setState3(false)
			return
		end

		if ref3.current ~= current then
			ref2.current = false
			ref3.current = current
			setState(v)
			setState2(nil)
			fn(false)
		end

		if ref4.current ~= current3 then
			userAvatarConfigurationsCache.invalidate(current)
			ref4.current = current3
		end

		if not ref2.current then
			setState3(true)
		end

		userAvatarConfigurationsCache.fetchCached(config, current, types)
			:andThen(function(p)
				if flag then
					return
				end

				setState(p.parsed.closeupCameraConfig)
				setState2(p.parsed.profileFrameAssetId)
				fn(false)
				ref2.current = true
				setState3(false)
			end)
			:catch(function(_)
				if flag then
					return
				end

				fn(true)
				ref2.current = true
				setState3(false)
			end)

		return function()
			flag = true
		end
	end, { current, current3, types })

	return state, state2, state3, state4
end

return useUserAvatarConfigurations
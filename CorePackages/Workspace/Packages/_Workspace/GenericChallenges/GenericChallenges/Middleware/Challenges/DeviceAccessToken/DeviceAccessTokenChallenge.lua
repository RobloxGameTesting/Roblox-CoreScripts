local HttpService = game:GetService("HttpService")
local GenericChallenges = script:FindFirstAncestor("GenericChallenges")
local parent = GenericChallenges.Parent
local useRoactService = require(parent.RobloxAppHooks).useRoactService
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector
local React = require(parent.React)
local useState = React.useState
local useEffect = React.useEffect
local Roact = require(parent.Roact)
local RoactNavigation = require(parent.RoactNavigation)
local AppLogging = require(parent.RoactServiceTags).AppLogging
local Foundation = require(parent.Foundation)
local IconSize = Foundation.Enums.IconSize
local Loading = Foundation.Loading

local DeviceAccessChallengeEvent = require(script.Parent.DeviceAccessChallengeEvent)
local ChallengeEventConstants = require(GenericChallenges.Utils.ChallengeEventConstants)

local GetFFlagLuaAppChallengeMoreTelemetryEnabled = require(GenericChallenges.Middleware.Flags.GetFFlagLuaAppChallengeMoreTelemetryEnabled)

local function DeviceAccessTokenChallenge(props)
	local roactService = useRoactService(AppLogging)

	local state, setState
	local state2, setState2
	local decoded = HttpService:JSONDecode(props.challengeMetadata)

	if GetFFlagLuaAppChallengeMoreTelemetryEnabled() then
		state, setState = useState(false)
		state2, setState2 = useState(false)
	end

	useEffect(function()
		roactService:logRobloxTelemetryEvent(DeviceAccessChallengeEvent, {}, {
			context = ChallengeEventConstants.ChallengeLifecycleEventConstants.ChallengeInitialized,
			challengeId = props.challengeId,
			tokenType = decoded.tokenType,
		})

		local accountService = props.accountService
		local errorCode

		if accountService and accountService:DeviceAccessTokenAvailable() then
			local httpServiceDecoded = HttpService:JSONDecode(accountService:GetDeviceAccessToken())
			errorCode = httpServiceDecoded.errorCode
			if errorCode == nil or errorCode == "" then
				httpServiceDecoded.accessToken.tokenType = decoded.tokenType
				if GetFFlagLuaAppChallengeMoreTelemetryEnabled() then
					setState(true)
				end
				props.onChallengeCompleted(HttpService:JSONEncode(httpServiceDecoded.accessToken))
				roactService:logRobloxTelemetryEvent(DeviceAccessChallengeEvent, {}, {
					context = ChallengeEventConstants.ChallengeLifecycleEventConstants.ChallengeCompleted,
					challengeId = props.challengeId,
					tokenType = decoded.tokenType,
				})
				return
			end
		end

		if GetFFlagLuaAppChallengeMoreTelemetryEnabled() then
			setState2(true)
		end
		props.onChallengeFailed(errorCode)
		roactService:logRobloxTelemetryEvent(DeviceAccessChallengeEvent, {}, {
			context = ChallengeEventConstants.ChallengeLifecycleEventConstants.ChallengeInvalidated,
			challengeId = props.challengeId,
			tokenType = decoded.tokenType,
			errorCode = errorCode,
		})
	end, {})

	local result = useSelector(function(p)
		return { screenSize = p.ScreenSize }
	end)

	local udim = UDim2.fromOffset(result.screenSize.X, result.screenSize.Y)

	return Roact.createElement("Frame", {
		Size = udim,
		BackgroundTransparency = 0.2,
		Active = true,
	}, {
		Spinner = Roact.createElement(Loading, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			size = IconSize.Large,
		}),
		NavigationEvents = if GetFFlagLuaAppChallengeMoreTelemetryEnabled()
			then Roact.createElement(RoactNavigation.NavigationEvents, {
				onWillBlur = function()
					if not state and not state2 then
						roactService:logRobloxTelemetryEvent(DeviceAccessChallengeEvent, {}, {
							context = ChallengeEventConstants.ChallengeLifecycleEventConstants.ChallengeAbandoned,
							challengeId = props.challengeId,
							tokenType = decoded.tokenType,
						})
					end
				end,
			})
			else nil,
	})
end

return DeviceAccessTokenChallenge
local HttpService = game:GetService("HttpService")
local GenericChallenges = script:FindFirstAncestor("GenericChallenges")
local parent = GenericChallenges.Parent
local React = require(parent.React)
local useRoactService = require(parent.RobloxAppHooks).useRoactService
local AppLogging = require(parent.RoactServiceTags).AppLogging
local Foundation = require(parent.Foundation)
local IconSize = Foundation.Enums.IconSize
local Loading = Foundation.Loading

local DeviceIntegrityChallengeEvent = require(script.Parent.DeviceIntegrityChallengeEvent)

local GetFFlagEnableTransparentDeviceIntegrityChallengeSpinner = require(GenericChallenges.Middleware.Flags.GetFFlagEnableTransparentDeviceIntegrityChallengeSpinner)

local GetFFlagEnableNewDeviceIntegrityFailureHandling = require(GenericChallenges.Middleware.Flags.GetFFlagEnableNewDeviceIntegrityFailureHandling)
local useEffect = React.useEffect
local ChallengeEventConstants = require(GenericChallenges.Utils.ChallengeEventConstants)
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector
game:DefineFastInt("DeviceIntegrityNativeTimeoutMilliseconds", 450)

function constructAccountServiceParams(requestHash: string): string
	return HttpService:JSONEncode({ requestHash = requestHash })
end

local function DeviceIntegrityTokenChallenge(props)
	local roactService = useRoactService(AppLogging)

	useEffect(function()
		local decoded = HttpService:JSONDecode(props.challengeMetadata)
		roactService:logRobloxTelemetryEvent(DeviceIntegrityChallengeEvent, {}, {
			context = ChallengeEventConstants.ChallengeLifecycleEventConstants.ChallengeInitialized,
			challengeId = props.challengeId,
			integrityType = decoded.integrityType,
		})

		local accountService = props.accountService
		if accountService and accountService:DeviceIntegrityAvailable() then
			local decoded2

			if GetFFlagEnableNewDeviceIntegrityFailureHandling() then
				local json = HttpService:JSONEncode({
					requestHash = decoded.requestHash,
					timeoutMillis = game:GetFastInt("DeviceIntegrityNativeTimeoutMilliseconds"),
				})

				local deviceIntegrityTokenYield = accountService:GetDeviceIntegrityTokenYield(json)
				if deviceIntegrityTokenYield == nil or deviceIntegrityTokenYield == "" then
					roactService:logRobloxTelemetryEvent(DeviceIntegrityChallengeEvent, {}, {
						context = ChallengeEventConstants.ChallengeLifecycleEventConstants.ChallengeInvalidated,
						challengeId = props.challengeId,
						integrityType = decoded.integrityType,
					})

					props.onChallengeCompleted(HttpService:JSONEncode({
						redemptionToken = "",
						integrityType = decoded.integrityType,
					}))
					return
				end

				decoded2 = HttpService:JSONDecode(deviceIntegrityTokenYield)
			else
				decoded2 = HttpService:JSONDecode(
					accountService:GetDeviceIntegrityTokenYield(constructAccountServiceParams(decoded.requestHash))
				)
			end

			props.onChallengeCompleted(HttpService:JSONEncode({
				redemptionToken = decoded2.token,
				integrityType = decoded.integrityType,
			}))
			roactService:logRobloxTelemetryEvent(DeviceIntegrityChallengeEvent, {}, {
				context = ChallengeEventConstants.ChallengeLifecycleEventConstants.ChallengeCompleted,
				challengeId = props.challengeId,
				integrityType = decoded.integrityType,
				result = decoded2.result,
			})
			return
		end
		if GetFFlagEnableNewDeviceIntegrityFailureHandling() then
			roactService:logRobloxTelemetryEvent(DeviceIntegrityChallengeEvent, {}, {
				context = ChallengeEventConstants.ChallengeLifecycleEventConstants.ChallengeInvalidated,
				challengeId = props.challengeId,
				integrityType = decoded.integrityType,
			})

			props.onChallengeCompleted(HttpService:JSONEncode({
				redemptionToken = "",
				integrityType = decoded.integrityType,
			}))
			return
		end

		props.onChallengeFailed()
		roactService:logRobloxTelemetryEvent(DeviceIntegrityChallengeEvent, {}, {
			context = ChallengeEventConstants.ChallengeLifecycleEventConstants.ChallengeInvalidated,
			challengeId = props.challengeId,
			integrityType = decoded.integrityType,
		})
	end, {})
	local result = useSelector(function(p)
		return { screenSize = p.ScreenSize }
	end)
	local udim = UDim2.fromOffset(result.screenSize.X, result.screenSize.Y)
	if GetFFlagEnableTransparentDeviceIntegrityChallengeSpinner() then
		return React.createElement("Frame", {
			Size = udim,
			BackgroundTransparency = 1,
			Active = true,
		}, {
			Spinner = React.createElement(Loading, {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				size = IconSize.Large,
			}),
		})
	end
	return React.createElement("Frame", {
		Size = udim,
		BackgroundTransparency = 0.2,
		Active = true,
	}, {
		Spinner = React.createElement(Loading, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			size = IconSize.Large,
		}),
	})
end

return DeviceIntegrityTokenChallenge
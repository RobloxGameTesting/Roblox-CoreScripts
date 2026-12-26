local CorePackages = game:GetService("CorePackages")
local TeleportService = game:GetService("TeleportService")
local UserGameSettings = UserSettings():GetService("UserGameSettings")

local Foundation = require(CorePackages.Packages.Foundation)
local React = require(CorePackages.Packages.React)
local ReactOtter = require(CorePackages.Packages.ReactOtter)
local SignalsReact = require(CorePackages.Packages.SignalsReact)

local CoreScriptsCommon = require(CorePackages.Workspace.Packages.CoreScriptsCommon)
local CoreScriptsRoactCommon = require(CorePackages.Workspace.Packages.CoreScriptsRoactCommon)
local DataHydration = require(CorePackages.Workspace.Packages.DataHydration)
local Localization = require(CorePackages.Workspace.Packages.Localization)

local View = Foundation.View
local useTokens = Foundation.Hooks.useTokens

local SettingsShowSignal = CoreScriptsCommon.SettingsShowSignal
local Traversal = CoreScriptsRoactCommon.Traversal
local DataHydrationTypes = DataHydration.DataHydrationTypes
local getGameInfoStore = DataHydration.Game.getGameInfoStore
local Constants = Traversal.Constants
local TeleportBackButton = Traversal.TeleportBackButton
local TraversalTelemetry = Traversal.TraversalTelemetry
local useHistoryItems = Traversal.useHistoryItems
local useLocalization = Localization.Hooks.useLocalization

local FFlagUseTeleportTraversalHistory = Traversal.Flags.FFlagUseTeleportTraversalHistory
local FFlagUseLocalTraversalHistory = Traversal.Flags.FFlagUseLocalTraversalHistory
local FFlagAddTraversalBackButtonAnimation = Traversal.Flags.FFlagAddTraversalBackButtonAnimation
local defineFastFlag = game:DefineFastFlag("FixTraversalBackButtonAnimation", false)

local function TraversalBackButton(_)
	local tokens = useTokens()
	local ref = React.useRef(nil)
	local thirdPartyTeleportInfo, v = TeleportService:GetThirdPartyTeleportInfo(false)

	if thirdPartyTeleportInfo <= Constants.NO_UNIVERSE_ID or v <= Constants.NO_PLACE_ID then
		return nil
	end

	local state, setState = React.useState(false)
	React.useEffect(function()
		local connection = SettingsShowSignal:connect(function(p)
			setState(p)
		end)
		return function()
			connection:Disconnect()
		end
	end, {})

	React.useEffect(function()
		if state then
			TraversalTelemetry.sendBackButtonActionEvent({
				integration_id = "back_button",
				destination_universe_id = thirdPartyTeleportInfo,
				event_type = "impression",
			})
		end
	end, { state, thirdPartyTeleportInfo })

	local localization = useLocalization({ defaultBackButtonText = "CoreScripts.TopBar.Traversal.BackButtonDefault" })

	local callback = React.useCallback(function(p)
		local fetchGameInfo = getGameInfoStore(p).getAndFetchGameInfo(tostring(thirdPartyTeleportInfo))
		local data = fetchGameInfo.data(p)
		local status = fetchGameInfo.status(p)
		if not data or status ~= DataHydrationTypes.DataStatus.Ready then
			return localization.defaultBackButtonText
		end
		return data.name
	end, { thirdPartyTeleportInfo, getGameInfoStore })
	local signalState = SignalsReact.useSignalState(callback)

	local ref2
	if defineFastFlag then
		ref2 = React.useRef(nil)
	end

	local textLimitWidth = tokens.Size.Size_2500 * 2

	local ref3
	local animatedBinding
	local callback2
	local callback3
	if FFlagAddTraversalBackButtonAnimation then
		local ref4 = React.useRef(nil)
		local ref5 = React.useRef(nil)
		if defineFastFlag then
			ref3 = React.useRef(nil)
		end
		local fn

		local result = React.useMemo(function()
			return {
				duration = tokens.Time.Time_300,
				easingStyle = tokens.Ease.StandardOut,
			}
		end, { tokens })
		animatedBinding, fn = ReactOtter.useAnimatedBinding(0, function(p: number)
			ref4.current = nil
			if defineFastFlag then
				if not ref3.current and ref5.current and p == 1 then
					ref3.current = ref5.current
				end
				if p == 0 then
					ref5.current = 0
				end
			else
				ref5.current = nil
			end
		end)
		React.useEffect(function()
			if state then
				if defineFastFlag then
					if ref2.current ~= signalState then
						ref3.current = nil
						ref2.current = signalState
						if ref.current then
							fn(ReactOtter.ease(0.99, result))
						end
					else
						fn(ReactOtter.ease(1, result))
					end
				else
					fn(ReactOtter.ease(1, result))
				end
			else
				fn(ReactOtter.ease(0, result))
			end
			if defineFastFlag and ref2.current == nil then
				ref2.current = signalState
			end
		end, { state, result, signalState })
		callback2 = React.useCallback(function(x: number): UDim2
			if defineFastFlag then
				if ref3.current then
					return UDim2.new(0, x * ref3.current, 0, 0)
				end
				local xOffset

				if state and ref.current then
					local x2 = ref.current.AbsoluteSize.X
					if not ref4.current then
						ref4.current = ref.current.AbsoluteSize.X
					end

					if ref5.current and x2 <= ref5.current then
						return UDim2.new(0, if defineFastFlag then x2 else ref5.current, 0, 0)
					end
					if ref4.current and ref4.current ~= x2 then
						ref5.current = x2
					end
					xOffset = x * textLimitWidth
				else
					xOffset = x * (ref5.current or textLimitWidth)
				end
				return UDim2.new(0, xOffset, 0, 0)
			end
			if state and ref.current then
				local x2 = ref.current.AbsoluteSize.X
				if not ref4.current then
					ref4.current = ref.current.AbsoluteSize.X
				end
				if ref5.current and x2 <= ref5.current then
					return UDim2.new(0, ref5.current, 0, 0)
				end
				if ref4.current and ref4.current ~= x2 then
					ref5.current = x2
				end
			end
			return UDim2.new(0, x * textLimitWidth, 0, 0)
		end, { state })
		callback3 = React.useCallback(function(x)
			return x > 0 or state
		end, { state })
	end

	if FFlagAddTraversalBackButtonAnimation and not UserGameSettings.ReducedMotion then
		return React.createElement(View, {
			tag = "auto-y",
			Visible = animatedBinding:map(callback3),
			Size = animatedBinding:map(callback2),
			ZIndex = -1,
		}, {
			TraversalBackButton = React.createElement(TeleportBackButton, {
				text = signalState,
				textLimitWidth = textLimitWidth,
				ref = ref,
			}),
		})
	end
	return state and React.createElement(
		View,
		{ tag = "auto-xy shrink" },
		{
			TraversalBackButton = React.createElement(TeleportBackButton, {
				text = signalState,
				textLimitWidth = textLimitWidth,
				ref = ref,
			}),
		}
	)
end

return React.memo(TraversalBackButton)
local ProgressLoading = script:FindFirstAncestor("ProgressLoading")
local parent = ProgressLoading.Parent

local CoreGui = game:GetService("CoreGui")
local ExperienceService = game:GetService("ExperienceService")
local GuiService = game:GetService("GuiService")

local LoadingScreenTelemetry = require(ProgressLoading.LoadingScreenTelemetry)
local PlaceLauncherState = require(ProgressLoading.Enums.PlaceLauncherState)
local getLoadingScreenStore = require(ProgressLoading.Stores.getLoadingScreenStore)

local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local useLocalization = Localization.Hooks.useLocalization
local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local useTokens = Foundation.Hooks.useTokens
local normalizeFontFace = Foundation.Utility.normalizeFontFace

local queuePositionEnabled = game:GetEngineFeature("QueuePositionEnabled")
local FFlagEnableLuaAppsFollowUserId = require(parent.SharedFlags).FFlagEnableLuaAppsFollowUserId
local v = game:GetEngineFeature("ExperienceServiceFollowUserIdEnabled") and FFlagEnableLuaAppsFollowUserId

local function getStoreJoinState(p)
	local loadingScreenStore = getLoadingScreenStore(p)
	if p and loadingScreenStore and loadingScreenStore.getJoinState then
		return loadingScreenStore.getJoinState(p)
	end
	return ""
end

local function getStoreServerStatusText(player)
	local loadingScreenStore = getLoadingScreenStore(player)
	if player and loadingScreenStore and loadingScreenStore.getServerStatusText then
		return loadingScreenStore.getServerStatusText(player)
	end
	return ""
end

local function fn(props)
	local tokens = useTokens()
	local localization = useLocalization({
		queuedDescription = "InGame.ConnectionError.Description.FriendsServerIsFullWaitingToJoin",
		dontWantToWait = "InGame.ConnectionError.Description.DontWantToWait",
		joinNewServer = "InGame.ConnectionError.Action.JoinNewServer",
	})
	local ref = React.useRef(0)
	local ref2 = React.useRef(math.huge)

	local callback = React.useCallback(function()
		if ref.current == 0 then
			ref.current = 1
			ref2.current = tick()
			return
		end
		if tick() - ref2.current <= 0.5 then
			GuiService:ShowStatsBasedOnInputString("ConnectionHealth")
		end

		ref.current = 0
		ref2.current = math.huge
	end, {})

	local onActivated = React.useCallback(function()
		if not props.isSubjectToChinaPolicies then
			callback()
		end
	end, { props.isSubjectToChinaPolicies, callback })

	local signalState = SignalsReact.useSignalState(getStoreJoinState)
	local text = SignalsReact.useSignalBinding(getStoreServerStatusText)
	local ref3 = React.useRef(nil)

	React.useEffect(function()
		if signalState == PlaceLauncherState.Queued then
			ref3.current = os.clock()
		end
	end, { signalState })

	local onActivated2 = React.useCallback(function()
		local timeElapsedMs
		if ref3.current then
			timeElapsedMs = math.floor((os.clock() - ref3.current) * 1000)
		end

		LoadingScreenTelemetry.logQueuedStateButtonClick({
			buttonName = "JoinNewServer",
			joinTargetUserId = if v then ExperienceService:GetFollowUserId() else nil,

			placeId = props.placeId,
			positionInQueue = if queuePositionEnabled then ExperienceService:GetQueuePosition() else nil,
			timeElapsedMs = timeElapsedMs,
			universeId = props.universeId,
		})
		ExperienceService:LaunchExperience({ placeId = props.placeId })
	end, { props.placeId, props.universeId })

	return React.createElement(Foundation.View, {
		AnchorPoint = props.anchorPoint,
		AutoLocalize = true,
		Position = props.position,
		Size = props.size,
		tag = "col align-x-center align-y-bottom gap-xxlarge",
	}, {
		ServerStatusContainer = React.createElement(Foundation.View, {
			AutoLocalize = true,
			LayoutOrder = 1,
			tag = "col align-x-center align-y-bottom gap-xsmall auto-xy",
			onActivated = onActivated,
			stateLayer = { affordance = Foundation.Enums.StateLayerAffordance.None },
		}, {
			QueuedDescriptionText = if signalState == PlaceLauncherState.Queued and v and ExperienceService:GetFollowUserId() > 0
				then React.createElement(Foundation.Text, {
					LayoutOrder = 1,
					Text = localization.queuedDescription,
					tag = "auto-xy text-title-medium content-system-contrast",
				})
				else nil,

			ServerStatusText = React.createElement("TextLabel", {
				AutoLocalize = true,
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				LayoutOrder = 2,
				Size = UDim2.new(1, 0, 0, 0),
				FontFace = normalizeFontFace(tokens.Typography.TitleMedium.Font),
				TextSize = tokens.Typography.TitleMedium.FontSize,
				TextWrapped = true,
				TextScaled = false,
				TextColor3 = tokens.Color.System.Contrast.Color3,
				TextStrokeTransparency = 1,
				Text = text,
				TextXAlignment = Enum.TextXAlignment.Center,
				TextYAlignment = Enum.TextYAlignment.Center,
				ZIndex = 2,
				RootLocalizationTable = CoreGui:FindFirstChild("CoreScriptLocalization"),
			}),
		}),
		ActionContainer = if signalState == PlaceLauncherState.Queued
			then React.createElement(
				Foundation.View,
				{ LayoutOrder = 2, tag = "col align-x-center align-y-bottom gap-xsmall auto-xy" },
				{
					ActionButtonDescriptionText = React.createElement(Foundation.Text, {
						LayoutOrder = 1,
						Text = localization.dontWantToWait,
						tag = "auto-xy text-body-medium content-system-contrast",
					}),
					ActionButton = React.createElement(Foundation.Button, {
						LayoutOrder = 2,
						onActivated = onActivated2,
						text = localization.joinNewServer,
					}),
				}
			)
			else nil,
	})
end

return React.memo(fn)
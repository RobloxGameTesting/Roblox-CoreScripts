local ProgressLoading = script:FindFirstAncestor("ProgressLoading")
local parent = ProgressLoading.Parent

local CoreGui = game:GetService("CoreGui")
local ExperienceService = game:GetService("ExperienceService")
local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")

local LoadingScreenTelemetry = require(ProgressLoading.LoadingScreenTelemetry)
local PlaceLauncherState = require(ProgressLoading.Enums.PlaceLauncherState)
local getLoadingScreenStore = require(ProgressLoading.Stores.getLoadingScreenStore)

local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local useLocalization = Localization.Hooks.useLocalization
local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local queuePositionEnabled = game:GetEngineFeature("QueuePositionEnabled")
local SharedFlags = require(parent.SharedFlags)
local FIntAutoJoinNewServerTimeMs = SharedFlags.FIntAutoJoinNewServerTimeMs
local FFlagEnableLuaAppsFollowUserId = SharedFlags.FFlagEnableLuaAppsFollowUserId
local v = game:GetEngineFeature("ExperienceServiceFollowUserIdEnabled") and FFlagEnableLuaAppsFollowUserId

local useTokens = Foundation.Hooks.useTokens
local normalizeFontFace = Foundation.Utility.normalizeFontFace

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
		friendsServerIsFullJoiningNewServer = "InGame.ConnectionError.Description.FriendsServerIsFullJoiningNewServer",
		friendsServerIsFullWaitingToJoin = "InGame.ConnectionError.Description.FriendsServerIsFullWaitingToJoin",
		joinTheLine = "InGame.ConnectionError.Action.JoinTheLine",
		wantToJoinYourFriend = "InGame.ConnectionError.Description.WantToJoinYourFriend",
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

	local state, setState = React.useBinding(0)
	local ref3 = React.useRef(nil)
	local state2, setState2 = React.useState(false)

	local ref4 = React.useRef(nil)

	local callback2 = React.useCallback(function()
		setState2(false)
		if ref4.current then
			ref4.current:Disconnect()
			ref4.current = nil
		end
	end, {})

	local callback3 = React.useCallback(function()
		if ref4.current then
			return
		end

		setState2(true)

		local startTime = os.clock()
		local v = FIntAutoJoinNewServerTimeMs / 1000

		ref4.current = RunService.Heartbeat:Connect(function()
			local elapsed = os.clock() - startTime
			local clamped = math.clamp(elapsed / v * 100, 0, 100)
			setState(clamped)
			if clamped >= 100 then
				ExperienceService:LaunchExperience({ placeId = props.placeId })
				if ref4.current then
					ref4.current:Disconnect()
					ref4.current = nil
				end
			end
		end)
	end, { props.placeId })

	React.useEffect(function()
		if signalState == PlaceLauncherState.Queued then
			ref3.current = os.clock()
		end
	end, { signalState })

	React.useEffect(function()
		if signalState == PlaceLauncherState.Queued and v and ExperienceService:GetFollowUserId() > 0 then
			callback3()
		else
			callback2()
		end

		return function()
			callback2()
		end
	end, { signalState, callback3, callback2 })

	local onActivated2 = React.useCallback(function()
		callback2()

		local timeElapsedMs
		if ref3.current then
			timeElapsedMs = math.floor((os.clock() - ref3.current) * 1000)
		end

		LoadingScreenTelemetry.logQueuedStateButtonClick({
			buttonName = "JoinTheLine",
			joinTargetUserId = if v then ExperienceService:GetFollowUserId() else nil,

			placeId = props.placeId,
			positionInQueue = if queuePositionEnabled then ExperienceService:GetQueuePosition() else nil,
			timeElapsedMs = timeElapsedMs,
			universeId = props.universeId,
		})
	end, { props.placeId, props.universeId, callback2 })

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
					Text = if state2
						then localization.friendsServerIsFullJoiningNewServer
						else localization.friendsServerIsFullWaitingToJoin,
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
		ProgressBarContainer = if state2
			then React.createElement(Foundation.View, {
				LayoutOrder = 2,
				sizeConstraint = { MaxSize = Vector2.new(277, math.huge) },
				tag = "col align-x-center align-y-bottom gap-xsmall size-full-0 auto-y",
			}, {
				ProgressBar = React.createElement(Foundation.Progress, {
					shape = Foundation.Enums.ProgressShape.Bar,
					value = state,
				}),
			})
			else nil,

		ActionContainer = if signalState == PlaceLauncherState.Queued and state2 and v and ExperienceService:GetFollowUserId() > 0
			then React.createElement(
				Foundation.View,
				{ LayoutOrder = 3, tag = "col align-x-center align-y-bottom gap-xsmall auto-xy" },
				{
					ActionButtonDescriptionText = React.createElement(Foundation.Text, {
						LayoutOrder = 1,
						Text = localization.wantToJoinYourFriend,
						tag = "auto-xy text-body-medium content-system-contrast",
					}),
					ActionButton = React.createElement(Foundation.Button, {
						LayoutOrder = 2,
						onActivated = onActivated2,
						text = localization.joinTheLine,
					}),
				}
			)
			else nil,
	})
end

return React.memo(fn)
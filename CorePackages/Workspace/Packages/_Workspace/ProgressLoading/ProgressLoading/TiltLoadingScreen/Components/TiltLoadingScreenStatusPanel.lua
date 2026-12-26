local TiltLoadingScreen = script:FindFirstAncestor("TiltLoadingScreen")
local parent = TiltLoadingScreen.Parent
local parent2 = parent.Parent

local React = require(parent2.React)
local Foundation = require(parent2.Foundation)
local Localization = require(parent2.Localization)
local CoreGui = game:GetService("CoreGui")
local LocalizationService = game:GetService("LocalizationService")
local RunService = game:GetService("RunService")

local Constants = require(TiltLoadingScreen.Constants)
local Types = require(TiltLoadingScreen.Types)
local Footer = require(parent.Components.Footer)
local RatingBadgeSlot = require(parent.RatingDisplay.RatingBadgeSlot)

local Button = Foundation.Button
local Progress = Foundation.Progress
local Text = Foundation.Text
local View = Foundation.View
local Enums = Foundation.Enums

local useLocalization = Localization.Hooks.useLocalization
local SharedFlags = require(parent2.SharedFlags)
local FIntAutoJoinNewServerTimeMs = SharedFlags.FIntAutoJoinNewServerTimeMs
local FFlagLoadingScreenRatingBadge = SharedFlags.FFlagLoadingScreenRatingBadge
local isPioneerLaunch = require(parent2.PioneerUtils).isPioneerLaunch

local function localizeUiMessage(statusText: string) -- 1 equivalent call inferred from this helper
	local coreScriptLocalization = CoreGui:FindFirstChild("CoreScriptLocalization")
	if not coreScriptLocalization then
		return statusText
	end
	local success, result = pcall(function()
		local translator = coreScriptLocalization:GetTranslator(LocalizationService.RobloxLocaleId)
		return translator:Translate(CoreGui, statusText)
	end)
	return if success then result else statusText
end

local function TiltLoadingScreenStatusPanel(props)
	local localization = useLocalization({
		antiAddictionText = "Authentication.Login.WeChat.AntiAddictionText",
		dontWantToWait = "InGame.ConnectionError.Description.DontWantToWait",
		friendsServerIsFullJoiningNewServer = "InGame.ConnectionError.Description.FriendsServerIsFullJoiningNewServer",
		friendsServerIsFullWaitingToJoin = "InGame.ConnectionError.Description.FriendsServerIsFullWaitingToJoin",
		joinNewServer = "InGame.ConnectionError.Action.JoinNewServer",
		joinTheLine = "InGame.ConnectionError.Action.JoinTheLine",
		statusGameEnded = "InGame.ConnectionError.PlacelaunchGameEnded",
		statusHttpError = "InGame.ConnectionError.PlacelaunchHttpError",
		statusJoining = "InGame.ConnectionError.Joining",

		statusQueued = {
			"InGame.ConnectionError.Queue",
			POSITION = tostring(props.queuePosition or ""),
		},
		wantToJoinYourFriend = "InGame.ConnectionError.Description.WantToJoinYourFriend",
	})
	local ref = React.useRef(-math.huge)
	local state, setState = React.useBinding(0)
	local state2, setState2 = React.useState(false)
	local ref2 = React.useRef(nil)
	local ref3 = React.useRef(nil)

	local callback = React.useCallback(function()
		setState2(false)
		if ref2.current then
			ref2.current:Disconnect()
			ref2.current = nil
		end
	end, {})

	local callback2 = React.useCallback(function()
		if ref2.current then
			return
		end

		setState2(true)
		local startTime = os.clock()
		local v = FIntAutoJoinNewServerTimeMs / 1000

		ref2.current = RunService.Heartbeat:Connect(function()
			local elapsed = os.clock() - startTime
			local clamped = math.clamp(elapsed / v * 100, 0, 100)
			setState(clamped)
			if clamped >= 100 then
				callback()
				props.onAutoJoinNewServer()
			end
		end)
	end, { props.onAutoJoinNewServer, callback })

	React.useEffect(function()
		if props.status == Constants.QUEUED_STATE then
			ref3.current = os.clock()
		end
	end, { props.status })

	React.useEffect(function()
		if
			props.status == Constants.QUEUED_STATE
			and props.queueTreatment == Constants.AUTO_JOIN_TREATMENT
			and props.followUserId > 0
		then
			callback2()
		else
			callback()
		end

		return callback
	end, { props.status, props.queueTreatment, props.followUserId, callback2, callback })

	local onActivated = React.useCallback(function()
		if props.isSubjectToChinaPolicies then
			return
		end
		local now = os.clock()
		if now - ref.current <= Constants.DOUBLE_TAP_WINDOW_SECONDS then
			props.onShowConnectionHealth()
			ref.current = -math.huge
		else
			ref.current = now
		end
	end, { props.isSubjectToChinaPolicies, props.onShowConnectionHealth })

	local onActivated2 = React.useCallback(function()
		callback()
		props.onJoinTheLine(
			if ref3.current then math.floor((os.clock() - ref3.current) * 1000) else nil
		)
	end, { props.onJoinTheLine, callback })

	local onActivated3 = React.useCallback(function()
		props.onJoinNewServer(
			if ref3.current then math.floor((os.clock() - ref3.current) * 1000) else nil
		)
	end, { props.onJoinNewServer })

	local flag = props.status == Constants.QUEUED_STATE and props.queueTreatment == Constants.JOIN_NEW_SERVER_TREATMENT
	local v = props.status == Constants.QUEUED_STATE
		and props.queueTreatment == Constants.AUTO_JOIN_TREATMENT
		and props.followUserId > 0
		and state2

	local ratingDisplay = if FFlagLoadingScreenRatingBadge then props.ratingDisplay else nil
	local text
	if props.status == Constants.QUEUED_STATE and props.followUserId > 0 and props.queueTreatment ~= nil then
		text = if state2
			then localization.friendsServerIsFullJoiningNewServer
			else localization.friendsServerIsFullWaitingToJoin
	end

	local element
	if text then
		element = React.createElement(Text, {
			LayoutOrder = if ratingDisplay then 0 else 2,
			Text = text,
			tag = "auto-xy text-title-medium content-system-contrast",
			testId = "tilt-loading-screen-queue-description",
		})
	end

	local byStatus = {
		Joining = localization.statusJoining,
		GameEnded = localization.statusGameEnded,
		HttpError = localization.statusHttpError,
	}
	local entry = byStatus[props.status]
	local element2
	if props.isSubjectToChinaPolicies then
		element2 = React.createElement(Text, {
			LayoutOrder = if ratingDisplay then -1 else 1,
			Text = localization.antiAddictionText,
			tag = "size-full-0 auto-y text-title-medium text-wrap text-align-x-center content-system-contrast",
		})
	end

	local text2
	if props.status == Constants.QUEUED_STATE and props.queuePosition ~= nil then
		text2 = localization.statusQueued
	else
		text2 = entry or localizeUiMessage(props.statusText) -- inferred equivalent call
	end

	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		tag = "col align-x-center align-y-bottom gap-large size-full-0 auto-y padding-x-xlarge padding-bottom-xlarge",
		testId = "tilt-loading-screen-status-panel",
	}, {
		Policy = if ratingDisplay then element2 else nil,
		QueueDescription = if ratingDisplay then element else nil,
		RatingBadge = if ratingDisplay
			then React.createElement(
				View,
				{ LayoutOrder = 5, tag = "col align-x-center size-full-0 auto-y" },
				{
					Slot = React.createElement(RatingBadgeSlot, {
						ratingDisplay = ratingDisplay,
						variant = "Bare",
					}),
				}
			)
			else nil,

		Status = React.createElement(View, {
			LayoutOrder = if ratingDisplay then 6 else 1,
			tag = {
				["col align-x-center gap-small size-full-0 auto-y"] = true,
				["padding-bottom-small"] = isPioneerLaunch(),
			},
			onActivated = onActivated,
			stateLayer = { affordance = Enums.StateLayerAffordance.None },
			testId = "tilt-loading-screen-status",
		}, {
			Policy = if ratingDisplay then nil else element2,
			QueueDescription = if ratingDisplay then nil else element,
			StatusText = if text2 ~= ""
				then React.createElement(Text, {
					LayoutOrder = 3,
					Text = text2,
					tag = "size-full-0 auto-y text-body-small text-wrap text-align-x-center content-system-contrast",
				})
				else nil,
		}),

		Countdown = if state2
			then React.createElement(
				View,
				{ LayoutOrder = 2, tag = "col align-x-center size-full-0 auto-y" },
				{
					ProgressBar = React.createElement(Progress, {
						shape = Enums.ProgressShape.Bar,
						value = state,
						testId = "tilt-loading-screen-auto-join-progress",
					}),
				}
			)
			else nil,

		JoinNewServerAction = if flag
			then React.createElement(
				View,
				{ LayoutOrder = 3, tag = "col align-x-center gap-xsmall auto-xy" },
				{
					Description = React.createElement(Text, {
						LayoutOrder = 1,
						Text = localization.dontWantToWait,
						tag = "auto-xy text-body-medium content-system-contrast",
					}),
					Button = React.createElement(Button, {
						LayoutOrder = 2,
						onActivated = onActivated3,
						text = localization.joinNewServer,
						testId = "tilt-loading-screen-join-new-server",
					}),
				}
			)
			else nil,

		JoinTheLineAction = if v
			then React.createElement(
				View,
				{ LayoutOrder = 4, tag = "col align-x-center gap-xsmall auto-xy" },
				{
					Description = React.createElement(Text, {
						LayoutOrder = 1,
						Text = localization.wantToJoinYourFriend,
						tag = "auto-xy text-body-medium content-system-contrast",
					}),
					Button = React.createElement(Button, {
						LayoutOrder = 2,
						onActivated = onActivated2,
						text = localization.joinTheLine,
						testId = "tilt-loading-screen-join-the-line",
					}),
				}
			)
			else nil,

		RobloxWordmark = if isPioneerLaunch()
			then React.createElement(Footer, {
				LayoutOrder = if ratingDisplay then 7 else 5,
				textTestId = "tilt-loading-screen-pre-logo-text",
				wordmarkTestId = "tilt-loading-screen-roblox-wordmark",
			})
			else nil,
	})
end

return React.memo(TiltLoadingScreenStatusPanel)
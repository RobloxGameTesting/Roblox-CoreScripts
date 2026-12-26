local InterstitialAdPlayer = script:FindFirstAncestor("InterstitialAdPlayer")
local parent = InterstitialAdPlayer.Parent

local VideoPlayer = require(parent.VideoPlayer)
local React = require(parent.React)

local AdSession = require(InterstitialAdPlayer.AdSession)
local Environment = require(InterstitialAdPlayer.Environment)
local InterstitialAdPlayerTelemetry = require(InterstitialAdPlayer.InterstitialAdPlayerTelemetry)
local InterstitialAdPlayerView = require(InterstitialAdPlayer.Player.InterstitialAdPlayerView)
local PlusUpsell = require(InterstitialAdPlayer.PlusUpsell)
local types = require(InterstitialAdPlayer.types)
local useIconFontLoaded = require(InterstitialAdPlayer.Components.useIconFontLoaded)

local FFlagLuaAppInterstitialAdCreativeFields = require(InterstitialAdPlayer.Flags.FFlagLuaAppInterstitialAdCreativeFields)
local FFlagLuaAppInterstitialAdEndCard = require(InterstitialAdPlayer.Flags.FFlagLuaAppInterstitialAdEndCard)
local FFlagLuaAppInterstitialAdEndCardImage = require(InterstitialAdPlayer.Flags.FFlagLuaAppInterstitialAdEndCardImage)
local FFlagLuaAppInterstitialAdPlayerR1 = require(InterstitialAdPlayer.Flags.FFlagLuaAppInterstitialAdPlayerR1)
local FFlagLuaAppInterstitialAdPlayerR5 = require(InterstitialAdPlayer.Flags.FFlagLuaAppInterstitialAdPlayerR5)
local FFlagLuaAppInterstitialAdPlayerEvents = require(InterstitialAdPlayer.Flags.FFlagLuaAppInterstitialAdPlayerEvents)
local FFlagLuaAppInterstitialAdPlusUpsell = require(InterstitialAdPlayer.Flags.FFlagLuaAppInterstitialAdPlusUpsell)
local FFlagLuaAppInterstitialAdPlusUpsellForAll = require(InterstitialAdPlayer.Flags.FFlagLuaAppInterstitialAdPlusUpsellForAll)
local FFlagLuaAppStudioPrerollAdSimulation = require(InterstitialAdPlayer.Flags.FFlagLuaAppStudioPrerollAdSimulation)

local function fieldsOf(p) -- 2 equivalent calls inferred from this helper
	return p
end

local function sameView(p, view): boolean
	local fields = fieldsOf(p) -- inferred equivalent call
	local fields2 = fieldsOf(view) -- inferred equivalent call
	for k, field in fields do
		if fields2[k] ~= field then
			return false
		end
	end
	for k, field in fields2 do
		if fields[k] ~= field then
			return false
		end
	end
	return true
end

local function useGameName(gameName, placeId: number)
	local state, setState = React.useState(nil)
	React.useEffect(function()
		local gameName2 = gameName
		if gameName2 == nil then
			return nil
		end
		local flag = true
		task.spawn(function()
			local result = gameName2(placeId)
			if flag then
				setState(result)
			end
		end)
		return function()
			flag = false
		end
	end, { gameName, placeId })
	return state
end

local function useInterstitialAdPlayerViewModel(player)
	local host = player.host
	local environment = player.environment
	local config = host.config

	local ref = React.useRef(nil)
	if ref.current == nil then
		ref.current = AdSession.new(config)
	end
	local current = ref.current
	local ref2 = React.useRef(nil)
	local ref3 = React.useRef(Vector2.zero)
	local ref4 = React.useRef(Vector2.zero)

	local view, setView = React.useState(function()
		return current:view()
	end)
	local progress, setProgress = React.useBinding(0)
	local enterFade, setEnterFade = React.useBinding(0)
	local state, setState
	if FFlagLuaAppInterstitialAdPlayerR5 then
		state, setState = React.useBinding(0)
	end
	local state2, setState2
	if FFlagLuaAppInterstitialAdEndCard then
		state2, setState2 = React.useBinding(0)
	end
	local videoAspect, setVideoAspect = React.useState(16 / 9)
	local videoSize, setVideoSize = React.useState(nil)

	local ref5 = if FFlagLuaAppInterstitialAdPlusUpsell then React.useRef(nil) else nil

	local ref6 = if FFlagLuaAppInterstitialAdPlusUpsell then React.useRef(false) else nil

	local interstitialAdPlayerTelemetry =
		if FFlagLuaAppInterstitialAdPlayerEvents then environment.interstitialAdPlayerTelemetry else nil

	local callback = React.useCallback(
		function(items)
			for _, item in items do
				if item.kind == "Measure" then
					if
						FFlagLuaAppInterstitialAdPlayerEvents
						and interstitialAdPlayerTelemetry
						and item.event.name == "ImmersiveAdVideoProgress"
						and item.event.fields.video_progress == 0
					then
						interstitialAdPlayerTelemetry.logShown(config, host.experience)
					end

					local success, result = pcall(function()
						environment.sink(item.event, config, host.experience)
					end)
					if not success then
						warn(`InterstitialAdPlayer: couldn't send {item.event.name}: {result}`)
					end
				elseif item.kind == "Result" then
					if FFlagLuaAppInterstitialAdPlayerEvents and interstitialAdPlayerTelemetry then
						interstitialAdPlayerTelemetry.logClosed(config, host.experience, current.closeReason)
					end
					host.reportResult(item.result, item.watchedSeconds)
				elseif item.kind == "ReadyToEnter" then
					host.reportReadyToEnter()
				elseif item.kind == "CloseBrowser" then
					environment.closeBrowser()
				elseif FFlagLuaAppInterstitialAdPlusUpsell and item.kind == "ClosePlusUpsell" then
					local refCurrent = ref5.current
					ref5.current = nil
					if refCurrent then
						refCurrent()
					end
				end
			end
			setProgress(current:progress())
			setEnterFade(current:enterFadeProgress())
			if FFlagLuaAppInterstitialAdPlayerR5 then
				setState(current:pauseButtonFade())
			end
			if FFlagLuaAppInterstitialAdEndCard then
				setState2(current:endCardTime())
			end
			local view = current:view()
			setView(function(p)
				return if sameView(p, view) then p else view
			end)
		end,
		{
			current,
			config,
			host.experience,
			environment.sink,
			environment.closeBrowser,
			host.reportResult,
			host.reportReadyToEnter,
			if FFlagLuaAppInterstitialAdPlayerEvents then interstitialAdPlayerTelemetry else nil,
		}
	)

	local function togglePause() -- 2 equivalent calls inferred from this helper
		local userPaused = current.userPaused
		callback(current:togglePause())
		if interstitialAdPlayerTelemetry and current.userPaused ~= userPaused and current.result == nil then
			interstitialAdPlayerTelemetry.logPause(config, host.experience, current.userPaused)
		end
	end
	local function toggleMute() -- 1 equivalent call inferred from this helper
		local muted = current.muted
		callback(current:toggleMute())
		if interstitialAdPlayerTelemetry and current.muted ~= muted then
			interstitialAdPlayerTelemetry.logMute(config, host.experience, current.muted)
		end
	end
	local function toggleMenu()
		if current.overlay == "Menu" then
			callback(current:closeOverlay())
			return
		end
		callback(current:openOverlay("Menu"))

		if interstitialAdPlayerTelemetry and current.overlay == "Menu" then
			interstitialAdPlayerTelemetry.logOverflowMenu(config, host.experience, "Clicked")
		end
	end
	local function setVisible(visible: boolean)
		local backgrounded = current.backgrounded
		callback(current:setVisible(visible, environment.nowMs()))
		if interstitialAdPlayerTelemetry and current.backgrounded ~= backgrounded then
			if current.backgrounded then
				interstitialAdPlayerTelemetry.logAppBackgrounded(config, host.experience)
			else
				interstitialAdPlayerTelemetry.logAppForegrounded(config, host.experience)
			end
		end
	end

	local function endingTap(callback2, callback3) -- 3 equivalent calls inferred from this helper
		local flag = current.result == nil
		local result = callback2()
		if interstitialAdPlayerTelemetry and flag and current.result ~= nil then
			callback3()
		end
		callback(result)
	end
	local function reportAd(a: string, b: string) -- 1 equivalent call inferred from this helper
		local reportAd2 = environment.reportAd(config, host.userId, a, b)
		if interstitialAdPlayerTelemetry and reportAd2 then
			interstitialAdPlayerTelemetry.logReportAd(config, host.experience, "Submitted")
		end
		return reportAd2
	end

	React.useEffect(
		function()
			local connections = {
				environment.heartbeat:Connect(function(dt: number)
					local refCurrent = ref2.current
					local current2 = if refCurrent then refCurrent() else nil
					callback(current:advance({
						dt = dt,
						position = if current2 then current2.playbackPositionMs / 1000 else 0,
						length = if current2 and current2.videoLengthMs then current2.videoLengthMs / 1000 else 0,
						audioLevel = if current2 then current2.audioLevel else 0,
						nowMs = environment.nowMs(),
						screenSize = ref4.current,
						adSize = ref3.current,
					}))
				end),
				environment.inputBegan:Connect(function(input, flag: boolean)
					if input.KeyCode == Enum.KeyCode.Escape then
						if not flag or current.overlay ~= "ReportAd" then
							callback(current:back("Device"))
						end
					elseif input.KeyCode == Enum.KeyCode.ButtonB then
						if not environment.isTypingText() then
							callback(current:back("Device"))
						end
					elseif input.KeyCode == Enum.KeyCode.Space and not flag then
						if FFlagLuaAppInterstitialAdPlayerEvents then
							togglePause() -- inferred equivalent call
						else
							callback(current:togglePause())
						end
					end
				end),
				environment.leaveRequested:Connect(function()
					callback(current:back("Device"))
				end),
			}
			local fn = host.subscribeVisibility(function(visible: boolean)
				if FFlagLuaAppInterstitialAdPlayerEvents then
					setVisible(visible)
				else
					callback(current:setVisible(visible, environment.nowMs()))
				end
			end)
			return function()
				fn()
				for _, connection in connections do
					connection:Disconnect()
				end
			end
		end,
		{
			callback,
			current,
			environment.heartbeat,
			environment.nowMs,
			environment.inputBegan,
			environment.isTypingText,
			environment.leaveRequested,
			host.subscribeVisibility,
		}
	)

	if FFlagLuaAppInterstitialAdPlusUpsell then
		React.useEffect(
			function()
				local offersPlusUpsell = environment.offersPlusUpsell

				local shouldShowSubscriptionUpsell
				if FFlagLuaAppInterstitialAdPlusUpsellForAll then
					shouldShowSubscriptionUpsell = config.shouldShowSubscriptionUpsell ~= false
				else
					shouldShowSubscriptionUpsell = config.shouldShowSubscriptionUpsell == true
				end
				if offersPlusUpsell == nil or not shouldShowSubscriptionUpsell then
					return nil
				end
				local flag = true
				task.spawn(function()
					local offersPlusUpsell2 = offersPlusUpsell(host.userId)
					if flag then
						callback(current:setOffersPlusUpsell(offersPlusUpsell2))
					end
				end)
				return function()
					flag = false
				end
			end,
			{
				callback,
				current,
				environment.offersPlusUpsell,
				host.userId,
				config.shouldShowSubscriptionUpsell,
			}
		)

		React.useEffect(function()
			return function()
				local current = ref5.current
				ref5.current = nil
				if current then
					current()
				end
			end
		end, {})
	end

	local controlsVisible = useIconFontLoaded(environment.preloadFonts)
	if FFlagLuaAppInterstitialAdPlayerEvents then
		local showsEndCard = view.showsEndCard == true or controlsVisible and view.showsBackButton == true
		local ref7 = React.useRef(false)
		local ref8 = React.useRef(nil)

		React.useEffect(function()
			local refCurrent = ref8.current
			ref8.current = view.overlay

			if
				interstitialAdPlayerTelemetry == nil
				or refCurrent == nil
				or refCurrent == view.overlay
				or current.result ~= nil
				or refCurrent == "Menu" and view.overlay ~= nil
			then
				return
			end
			if refCurrent == "Menu" then
				interstitialAdPlayerTelemetry.logOverflowMenu(config, host.experience, "Closed")
			elseif refCurrent == "WhyThisAd" then
				interstitialAdPlayerTelemetry.logWhyThisAd(config, host.experience, "Closed")
			elseif refCurrent == "ReportAd" then
				interstitialAdPlayerTelemetry.logReportAd(config, host.experience, "Closed")
			elseif refCurrent == "PlusUpsell" then
				interstitialAdPlayerTelemetry.logPlusUpsell(config, host.experience, "Closed")
			elseif refCurrent == "Browser" then
				interstitialAdPlayerTelemetry.logClickout(config, host.experience, "Closed")
			end
		end, { view.overlay, config, host.experience, interstitialAdPlayerTelemetry, current.result })
		React.useEffect(function()
			if interstitialAdPlayerTelemetry and controlsVisible and view.canSkip then
				interstitialAdPlayerTelemetry.logSkip(config, host.experience, "Shown")
			end
		end, { view.canSkip, controlsVisible, config, host.experience, interstitialAdPlayerTelemetry })
		React.useEffect(function()
			if interstitialAdPlayerTelemetry and showsEndCard ~= ref7.current and current.result == nil then
				interstitialAdPlayerTelemetry.logBack(config, host.experience, showsEndCard and "Shown" or "Hidden")
			end
			ref7.current = showsEndCard
		end, { showsEndCard, config, host.experience, interstitialAdPlayerTelemetry, current.result })
		React.useEffect(function()
			if interstitialAdPlayerTelemetry and view.showsEndCard then
				interstitialAdPlayerTelemetry.logEndCard(config, host.experience)
				interstitialAdPlayerTelemetry.logSkip(config, host.experience, "Shown")
			end
		end, { view.showsEndCard, config, host.experience, interstitialAdPlayerTelemetry })
	end

	if
		FFlagLuaAppInterstitialAdPlayerR1
		and FFlagLuaAppInterstitialAdEndCard
		and not FFlagLuaAppInterstitialAdPlayerR5
	then
		local advertiserLogo = config.advertiserLogo
		local videoShown = type(advertiserLogo) == "string"
			and advertiserLogo ~= ""
			and view.showsEndCardAfterVideo == true
			and view.videoShown == true
		React.useEffect(function()
			if videoShown and environment.preloadImage then
				environment.preloadImage(advertiserLogo)
			end
		end, { videoShown, advertiserLogo, environment.preloadImage })
	end

	local endCardImage = if FFlagLuaAppInterstitialAdEndCardImage and type(config.endCardImage) == "string" and config.endCardImage ~= ""
		then config.endCardImage
		else nil

	if FFlagLuaAppInterstitialAdEndCardImage then
		local videoShown = endCardImage ~= nil and view.showsEndCardAfterVideo == true and view.videoShown == true
		React.useEffect(function()
			if videoShown and environment.preloadImage then
				environment.preloadImage(endCardImage)
			end
		end, { videoShown, endCardImage, environment.preloadImage })
	end

	local gameName
	if FFlagLuaAppInterstitialAdEndCard and not FFlagLuaAppInterstitialAdPlayerR1 then
		gameName = useGameName(environment.gameName, host.experience.placeId)
	end

	local isReportAd = view.overlay == "ReportAd"
	local illegalContentReportingUrl = React.useMemo(function()
		return environment.illegalContentReportingUrl(config.creativeAssetId, host.userId)
	end, { environment.illegalContentReportingUrl, config.creativeAssetId, host.userId, isReportAd })

	local v = if FFlagLuaAppInterstitialAdPlayerEvents
		then React.useCallback(
			function(p: string)
				if interstitialAdPlayerTelemetry and current.overlay == "WhyThisAd" then
					interstitialAdPlayerTelemetry.logLearnMore(
						config,
						host.experience
					)
				end
				environment.openExternally(p)
			end,
			{
				interstitialAdPlayerTelemetry,
				config,
				host.experience,
				environment.openExternally,
				current.overlay,
			}
		)
		else nil

	return {
		view = view,
		progress = progress,
		enterFade = enterFade,
		pauseButtonFade = if FFlagLuaAppInterstitialAdPlayerR5 then state else nil,
		videoAspect = videoAspect,
		videoSize = videoSize,
		controlsVisible = controlsVisible,
		advertiserLogo = config.advertiserLogo,
		endCardImage = endCardImage,
		ctaButtonType = config.ctaButtonType,
		advertiserName = config.advertiserName or "",

		endCardTitle = if FFlagLuaAppInterstitialAdCreativeFields then config.endCardTitle else nil,
		displayUrl = if FFlagLuaAppInterstitialAdCreativeFields then config.displayUrl else nil,
		payerName = config.payerName or "",
		learnMoreUrl = environment.learnMoreUrl,
		reportAbuse = function(a: string, b: string)
			if FFlagLuaAppInterstitialAdPlayerEvents then
				return reportAd(a, b) -- inferred equivalent call
			end

			return (environment.reportAd(config, host.userId, a, b))
		end,
		reportAnalytics = if FFlagLuaAppStudioPrerollAdSimulation then environment.reportAdAnalytics else nil,
		illegalContentReportingUrl = illegalContentReportingUrl,
		video = {
			Component = environment.VideoDisplay,
			content = config.video,
			shouldPlay = view.isActive and not view.isHeld,
			muted = view.muted,
			playbackStateRef = ref2,
			onLoadingStateChanged = function(p)
				if p == VideoPlayer.VideoLoadingState.Loaded then
					callback(current:videoLoaded())
				elseif p == VideoPlayer.VideoLoadingState.Failed then
					callback(current:videoFailed())
				end
			end,
			onVideoEnded = function()
				callback(current:videoEnded())
			end,
			onAspectRatioChanged = function(p: number)
				setVideoAspect(p)

				if current:isActive() then
					host.requestScreenOrientation(p > 1 and "Landscape" or "Portrait")
				end
			end,
		},
		onScreenSize = function(guiObject)
			ref4.current = guiObject.AbsoluteSize
		end,
		onVideoSize = function(guiObject)
			ref3.current = guiObject.AbsoluteSize
			setVideoSize(guiObject.AbsoluteSize)
		end,
		onTogglePause = function()
			if FFlagLuaAppInterstitialAdPlayerEvents then
				togglePause() -- inferred equivalent call
			else
				callback(current:togglePause())
			end
		end,
		onToggleMute = function()
			if FFlagLuaAppInterstitialAdPlayerEvents then
				toggleMute() -- inferred equivalent call
			else
				callback(current:toggleMute())
			end
		end,
		onToggleMenu = function()
			if FFlagLuaAppInterstitialAdPlayerEvents then
				toggleMenu()
			else
				callback(if current.overlay == "Menu" then current:closeOverlay() else current:openOverlay("Menu"))
			end
		end,
		onOpenOverlay = function(overlay)
			callback(current:openOverlay(overlay))

			if
				FFlagLuaAppInterstitialAdPlayerEvents
				and interstitialAdPlayerTelemetry
				and current.overlay == overlay
			then
				if overlay == "WhyThisAd" then
					interstitialAdPlayerTelemetry.logWhyThisAd(config, host.experience, "Clicked")
				elseif overlay == "ReportAd" then
					interstitialAdPlayerTelemetry.logReportAd(config, host.experience, "Clicked")
				end
			end
		end,
		onClickOut = function()
			if not current:canOpenOverlay("Browser") then
				return
			end

			local browser = environment.openBrowser(config.clickThroughUrl, function()
				if current.overlay == "Browser" then
					callback(current:closeOverlay())
				end
			end)
			if browser then
				callback(current:openOverlay("Browser"))

				if
					FFlagLuaAppInterstitialAdPlayerEvents
					and interstitialAdPlayerTelemetry
					and current.overlay == "Browser"
				then
					interstitialAdPlayerTelemetry.logClickout(config, host.experience, "Clicked")
				end
			end
		end,
		onCloseOverlay = function()
			callback(current:closeOverlay())
		end,
		onSkip = function()
			if FFlagLuaAppInterstitialAdPlayerEvents then
				endingTap(function() -- inferred equivalent call
					return current:skip()
				end, function()
					interstitialAdPlayerTelemetry.logSkip(
						config,
						host.experience,
						"Clicked"
					)
				end)
			else
				callback(current:skip())
			end
		end,
		onBack = function()
			if FFlagLuaAppInterstitialAdPlayerEvents then
				endingTap(function() -- inferred equivalent call
					return current:back("Button")
				end, function()
					interstitialAdPlayerTelemetry.logBack(
						config,
						host.experience,
						"Clicked"
					)
				end)
			else
				callback(current:back("Button"))
			end
		end,
		onOpenPlusUpsell = if FFlagLuaAppInterstitialAdPlusUpsell
			then function(p)
				local openPlusUpsell = environment.openPlusUpsell
				local ref = ref5
				if environment.countPlusUpsell then
					environment.countPlusUpsell("tapped", p)
				end
				if openPlusUpsell == nil or not current:canOpenOverlay("PlusUpsell") then
					return
				end
				callback(current:openOverlay("PlusUpsell"))
				if environment.ensureLocalPlayer then
					environment.ensureLocalPlayer(host.userId)
				end
				local current2 = openPlusUpsell(host.experience.universeId, p, {
					onClosed = function(flag: boolean)
						ref.current = nil
						if flag then
							callback(current:setOffersPlusUpsell(false))
						end
						if current.overlay == "PlusUpsell" then
							callback(current:closeOverlay())
						end

						if FFlagLuaAppInterstitialAdPlayerR1 and flag and current.phase == "EndCard" then
							callback(current:setAwaitingPlusGrant(true))
						end
					end,
					onGrantChecksEnded = if FFlagLuaAppInterstitialAdPlayerR1
						then function()
							callback(current:setAwaitingPlusGrant(false))
						end
						else nil,

					onSubscribed = function()
						ref.current = nil

						if FFlagLuaAppInterstitialAdPlayerR1 then
							if current:isActive() or current.phase == "EndCard" then
								callback(current:subscribedToPlus())
							end
						elseif current:isActive() then
							callback(current:subscribedToPlus())
						end
					end,
				})
				if current2 then
					ref.current = current2

					if
						FFlagLuaAppInterstitialAdPlayerEvents
						and interstitialAdPlayerTelemetry
						and current.overlay == "PlusUpsell"
					then
						interstitialAdPlayerTelemetry.logPlusUpsell(config, host.experience, "Clicked", p)
					end
				else
					callback(current:closeOverlay())
				end
			end
			else nil,

		onPlusUpsellChipShown = if FFlagLuaAppInterstitialAdPlusUpsell
			then function()
				if not ref6.current and environment.countPlusUpsell then
					ref6.current = true
					environment.countPlusUpsell("shown", "chip")
					if FFlagLuaAppInterstitialAdPlayerEvents and interstitialAdPlayerTelemetry then
						interstitialAdPlayerTelemetry.logPlusUpsell(config, host.experience, "Shown", "chip")
					end
				end
			end
			else nil,

		onEndCardPlay = if FFlagLuaAppInterstitialAdEndCard
			then function()
				if FFlagLuaAppInterstitialAdPlayerEvents then
					endingTap(function() -- inferred equivalent call
						return current:playFromEndCard()
					end, function()
						interstitialAdPlayerTelemetry.logSkip(
							config,
							host.experience,
							"Clicked"
						)
					end)
				else
					callback(current:playFromEndCard())
				end
			end
			else nil,

		onEndCardImage = if FFlagLuaAppInterstitialAdEndCardImage
			then function(p)
				if environment.countEndCardImage then
					environment.countEndCardImage(p)
				end
			end
			else nil,

		gameName = if FFlagLuaAppInterstitialAdEndCard then gameName else nil,
		universeId = if FFlagLuaAppInterstitialAdEndCard then host.experience.universeId else nil,
		endCardTime = if FFlagLuaAppInterstitialAdEndCard then state2 else nil,
		onOpenExternally = if FFlagLuaAppInterstitialAdPlayerEvents then v else environment.openExternally,
	}
end

return useInterstitialAdPlayerViewModel
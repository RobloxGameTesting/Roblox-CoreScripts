local SocialCarousel = script:FindFirstAncestor("SocialCarousel")
local parent = SocialCarousel.Parent
local React = require(parent.React)
local CollectionViews = require(parent.CollectionViews)
local Foundation = require(parent.Foundation)
local RobloxAppHooks = require(parent.RobloxAppHooks)
local RobloxAppEnums = require(parent.RobloxAppEnums)

local useMarqueeActiveTiles = require(script.Parent.useMarqueeActiveTiles).useMarqueeActiveTiles
local MarqueeTextMotion = require(SocialCarousel.Components.MarqueeText.MarqueeTextMotion)
local useNavigationFocus = require(parent.Navigation).useNavigationFocus
local createMarqueeSessionStore = require(SocialCarousel.Stores.MarqueeSession.createMarqueeSessionStore)

local getMarqueeSessionStore = require(SocialCarousel.Stores.MarqueeSession.getMarqueeSessionStore).getMarqueeSessionStore
local MarqueeScrollContext = require(SocialCarousel.Stores.MarqueeSession.MarqueeScrollContext)
local Tile = require(SocialCarousel.Common.Enums).Tile
local FFlagSocialCarouselInGameTitleMarquee = require(parent.SharedFlags).FFlagSocialCarouselInGameTitleMarquee

local v = {}

local function isHomeBlurredOrJoinCardOpen(navigationFocus: boolean?, joinPopoverUserId: string?): boolean -- 1 equivalent call inferred from this helper
	return navigationFocus ~= true or joinPopoverUserId ~= nil
end

local function isIdleMarqueeEnabled(deviceType): boolean -- 1 equivalent call inferred from this helper
	return deviceType == RobloxAppEnums.DeviceType.Phone or deviceType == RobloxAppEnums.DeviceType.Tablet
end

local function isDesktopHoverEnabled(deviceType, navigationFocus: boolean, joinPopoverUserId: string?): boolean -- 1 equivalent call inferred from this helper
	return deviceType == RobloxAppEnums.DeviceType.Desktop and navigationFocus == true and joinPopoverUserId == nil
end

local function isConsoleFocusEnabled(deviceType, navigationFocus: boolean, joinPopoverUserId: string?): boolean -- 1 equivalent call inferred from this helper
	return deviceType == RobloxAppEnums.DeviceType.Console and navigationFocus == true and joinPopoverUserId == nil
end

local function useCarouselMarquee(
	p,
	list,
	joinPopoverUserId: string?,
	data,
	joinPopoverUserIdRef,
	joinSheetUserIdRef,
	p2: string?,
	flag: boolean?
)
	local deviceType = RobloxAppHooks.useDeviceType()
	local reducedMotion = Foundation.Hooks.usePreferences().reducedMotion
	local navigationFocus = useNavigationFocus()
	local homeBlurredOrJoinCardOpen = isHomeBlurredOrJoinCardOpen(navigationFocus, joinPopoverUserId) -- inferred equivalent call
	local flag2 = flag == true
	local idleMarqueeEnabled = flag2 and isIdleMarqueeEnabled(deviceType) -- inferred equivalent call
	local desktopHoverEnabled = flag2 and isDesktopHoverEnabled(deviceType, navigationFocus, joinPopoverUserId) -- inferred equivalent call
	local consoleFocusEnabled = flag2 and isConsoleFocusEnabled(deviceType, navigationFocus, joinPopoverUserId) -- inferred equivalent call
	local manualMarqueeEnabled = desktopHoverEnabled or consoleFocusEnabled

	local isPhone = flag2
		and (deviceType == RobloxAppEnums.DeviceType.Phone or deviceType == RobloxAppEnums.DeviceType.Tablet)

	local marqueeSessionStore = React.useMemo(function()
		return createMarqueeSessionStore()
	end, {})
	local marqueeSessionStore2 = if flag2 and p2 ~= nil then getMarqueeSessionStore(p2) else marqueeSessionStore

	local ref = React.useRef(nil)
	local ref2 = React.useRef(false)
	local ref3 = React.useRef(0)
	if not ref2.current then
		ref2.current = true
		if flag2 then
			ref3.current = marqueeSessionStore2.beginMount()
			local currentScroll = marqueeSessionStore2.getCurrentScroll()
			local heldScroll = marqueeSessionStore2.getHeldScroll()
			if homeBlurredOrJoinCardOpen and currentScroll ~= nil then
				ref.current = currentScroll
				marqueeSessionStore2.holdCurrentScroll()
			elseif heldScroll ~= nil then
				ref.current = heldScroll
				marqueeSessionStore2.discardHeldScroll()
			end
		end
	end
	local ref4 = React.useRef(marqueeSessionStore2)
	ref4.current = marqueeSessionStore2
	local ref5 = React.useRef(homeBlurredOrJoinCardOpen)
	ref5.current = homeBlurredOrJoinCardOpen
	local ref6 = React.useRef(flag2)
	ref6.current = flag2

	React.useEffect(
		function()
			if navigationFocus == true then
				if FFlagSocialCarouselInGameTitleMarquee and joinSheetUserIdRef ~= nil then
					joinSheetUserIdRef.current = nil
				end
				marqueeSessionStore2.notifyHomeFocused()
			end
		end,
		{
			navigationFocus,
			marqueeSessionStore2,
			if FFlagSocialCarouselInGameTitleMarquee then joinSheetUserIdRef else nil,
		}
	)

	React.useEffect(function()
		if not flag2 then
			return
		end
		if homeBlurredOrJoinCardOpen then
			marqueeSessionStore2.holdCurrentScroll()
			return
		end
		if marqueeSessionStore2.isCurrentMount(ref3.current) then
			marqueeSessionStore2.discardHeldScroll()
		end
	end, { homeBlurredOrJoinCardOpen, marqueeSessionStore2, flag2, ref3 })
	React.useEffect(function()
		return function()
			if ref6.current ~= true or not ref5.current then
				return
			end
			if ref4.current.isCurrentMount(ref3.current) then
				ref4.current.holdCurrentScroll()
			end
		end
	end, {})
	local scrollContext = React.useMemo(function()
		if not flag2 then
			return nil
		end
		return {
			initialOffsetFor = function(tileId: string)
				local current = ref.current
				if current ~= nil and current.tileId == tileId then
					return current.offset
				end
				return nil
			end,
			saveOffset = function(p: string, p3: number)
				ref4.current.setCurrentScroll(p, p3)
			end,
			clearCurrentScroll = function(tileId: string)
				local current = ref.current
				if current ~= nil and current.tileId == tileId then
					ref.current = nil
				end
				ref4.current.clearCurrentScroll(tileId)
			end,
		}
	end, { flag2, ref, ref4 })
	local tiles = React.useMemo(function()
		local result = {}
		if list == nil then
			return result
		end
		for _, item in ipairs(list) do
			local presence = item.presence
			local lastLocation
			if item.tileType == Tile.Friend and presence ~= nil and presence.userPresenceType == "InGame" then
				lastLocation = presence.lastLocation
			end
			table.insert(result, {
				id = if item.id ~= nil then item.id else "",
				tileType = item.tileType,
				subtitle = lastLocation,
				presence = if presence ~= nil
					then {
						userPresenceType = presence.userPresenceType,
						lastLocation = presence.lastLocation,
					}
					else nil,
			})
		end

		return result
	end, { list })

	local direction = MarqueeTextMotion.textDirectionFromLocale(game:GetService("LocalizationService").RobloxLocaleId)
	local x = if data.containerFrame then data.containerFrame.AbsoluteSize.X else 0
	local columnGap = if data.appCompositionEnabled then data.gutter else data.columnGap
	local sideMargin = if data.appCompositionEnabled then 0 else data.sideMargin

	local v2
	if not data.isColdStartLayoutReady then
		v2 = 0
	elseif data.showSkeleton then
		v2 = (data.itemsPerRow or data.defaultSkeletonCount) + 1
	elseif list then
		v2 = #list
	else
		v2 = 0
	end

	local min = math.min(data.maxTilesToShow or v2, v2)
	local fractionalItemAmount = if data.appCompositionEnabled then 0 else data.fractionalItemAmount or 0
	local fractionalItemAmount2 = if min > (data.itemsPerRow or 0) then fractionalItemAmount else 0
	local carouselPeek = if data.appCompositionEnabled then data.carouselPeek else 0
	local tileWidth
	if data.itemsPerRow > 0 and x > 0 then
		tileWidth = CollectionViews.calculateItemWidth(
			data.itemsPerRow,
			columnGap or 0,
			sideMargin or 0,
			x,
			fractionalItemAmount2 or 0,
			carouselPeek or 0
		)
	else
		tileWidth = 0
	end

	local tileCount = if not data.showSkeleton and list then #list else 0

	local containerWidth = math.max(0, x - 2 * (sideMargin or 0))
	local marqueeActiveTiles = useMarqueeActiveTiles(p, {
		tileCount = tileCount,
		containerWidth = containerWidth,
		tileWidth = tileWidth,
		columnGap = columnGap or 0,
		tiles = tiles,
		direction = direction,
		reducedMotion = reducedMotion,
		idleSequenceEnabled = idleMarqueeEnabled,
		manualMarqueeEnabled = manualMarqueeEnabled,
		homeBlurredOrJoinCardOpen = homeBlurredOrJoinCardOpen,
		joinPopoverUserId = joinPopoverUserId,
		joinPopoverUserIdRef = joinPopoverUserIdRef,
		joinSheetUserIdRef = joinSheetUserIdRef,
		isDesktop = deviceType == RobloxAppEnums.DeviceType.Desktop,
		loopsRemainingStore = marqueeSessionStore2,
		restoredTileId = if ref.current ~= nil then ref.current.tileId else nil,
		marqueeEnabled = flag2,
	})

	return {
		activeByIndex = if flag2 then marqueeActiveTiles.activeByIndex else v,
		isPaused = marqueeActiveTiles.isPaused or homeBlurredOrJoinCardOpen,
		onMarqueeFinished = if flag2 then marqueeActiveTiles.onMarqueeFinished else nil,
		onManualMarqueeStart = if flag2 then marqueeActiveTiles.onManualMarqueeStart else nil,
		onManualMarqueeEnd = if flag2 then marqueeActiveTiles.onManualMarqueeEnd else nil,
		marqueeRunId = if flag2 then marqueeActiveTiles.marqueeRunId else nil,
		handsOff = idleMarqueeEnabled,
		desktopEnabled = desktopHoverEnabled,
		consoleEnabled = consoleFocusEnabled,
		marqueeShortTitlesEnabled = isPhone,
		scrollContext = scrollContext,
	}
end

return { useCarouselMarquee = useCarouselMarquee }
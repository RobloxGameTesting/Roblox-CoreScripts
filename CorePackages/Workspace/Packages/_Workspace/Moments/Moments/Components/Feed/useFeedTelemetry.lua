local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)

local FeedTypes = require(script.Parent.FeedTypes)
local NavigationDestinationType = require(Moments.Enums.NavigationDestinationType)

local FFlagMomentsFixRecommendationImpressionLifecycle = require(Moments.Flags.FFlagMomentsFixRecommendationImpressionLifecycle)
local FFlagMomentsNavigationEvent = require(Moments.Flags.FFlagMomentsNavigationEvent)
local FFlagMomentsEndDwellWhenAppHidden = require(Moments.Flags.FFlagMomentsEndDwellWhenAppHidden)
local FFlagMomentsDeferAvatarPostsHydration = require(parent.SharedFlags).FFlagMomentsDeferAvatarPostsHydration

local HttpService = game:GetService("HttpService")

local function isAway(current) -- 3 equivalent calls inferred from this helper
	local getIsAway = current.getIsAway
	return getIsAway ~= nil and getIsAway(false)
end

local function mintViewId(): string -- 3 equivalent calls inferred from this helper
	return HttpService:GenerateGUID(false)
end

local function resolvePagerDestination(current, itemId: string?, currentIndex: number) -- 1 equivalent call inferred from this helper
	if current ~= nil and itemId ~= nil and current.leftItemId == itemId and current.toIndex == currentIndex then
		return current.destination
	end
	return NavigationDestinationType.Unknown
end

local function useFeedTelemetry(pager, data)
	local active = data.active

	local ref = React.useRef(nil)
	local ref2 = React.useRef(1)
	local ref3 = React.useRef(0)
	local ref4 = React.useRef(nil)
	local ref5 = React.useRef(nil)
	local ref6 = React.useRef(nil)

	local ref7 = React.useRef(data.telemetry)
	ref7.current = data.telemetry
	local ref8 = React.useRef(data.recommendationSource)
	ref8.current = data.recommendationSource
	local ref9 = React.useRef(data.getAttribution)
	ref9.current = data.getAttribution
	local ref10 = React.useRef(data.onItemBecameActive)
	ref10.current = data.onItemBecameActive
	local ref11 = React.useRef(data.onEndStateReached)
	ref11.current = data.onEndStateReached
	local ref12 = React.useRef(data.onViewEnded)
	ref12.current = data.onViewEnded
	local ref13 = React.useRef(data.inactiveDestination)
	ref13.current = data.inactiveDestination

	local ref14 = React.useRef(active)
	ref14.current = active

	local ref15 = if FFlagMomentsEndDwellWhenAppHidden
		then React.useRef({ getIsAway = data.getIsAway, pager = pager, visible = true })
		else nil

	if FFlagMomentsEndDwellWhenAppHidden then
		ref15.current.getIsAway = data.getIsAway
		ref15.current.pager = pager
		ref15.current.visible = data.visible ~= false
	end

	local flushView = React.useCallback(function(destination)
		local current = ref.current
		if current == nil then
			return nil
		end
		local current2 = ref3.current
		if ref4.current ~= nil then
			current2 += os.clock() - ref4.current
		end
		local refCurrent = ref5.current
		ref.current = nil
		ref4.current = nil
		ref3.current = 0
		ref5.current = nil

		if current2 <= 0 then
			return refCurrent
		end
		ref7.current.logView(current, {
			durationSeconds = current2,
			itemPosition = ref2.current,

			recommendationSource = ref8.current,
		})
		local current3 = ref12.current
		if FFlagMomentsNavigationEvent and refCurrent ~= nil and current3 ~= nil then
			current3(current, {
				viewId = refCurrent,
				durationSeconds = current2,
				itemPosition = ref2.current,
				destination = destination or NavigationDestinationType.Unknown,
			})
		end
		return refCurrent
	end, {})

	React.useEffect(function()
		local effect = Signals.createEffect(function(p)
			local currentItem = pager.getCurrentItem(p)
			local pagerDestination
			if FFlagMomentsNavigationEvent then
				local current = ref.current

				pagerDestination = resolvePagerDestination( -- inferred equivalent call
					ref6.current,
					if current ~= nil then current.itemId else nil,
					pager.getCurrentIndex(false)
				)

				ref6.current = nil
			end
			local current
			if FFlagMomentsDeferAvatarPostsHydration and currentItem ~= nil then
				current = ref9.current(currentItem, p)
				local refCurrent = ref.current
				if refCurrent ~= nil and current ~= nil and refCurrent.itemId == current.itemId then
					return
				end
			end
			flushView(pagerDestination)
			if currentItem == nil then
				return
			end

			if
				(currentItem.kind == "endState" or currentItem.kind == "caughtUp")
				and ref14.current
				and ref11.current
			then
				ref11.current(pager.getCurrentIndex(false))
			end
			if not FFlagMomentsDeferAvatarPostsHydration then
				current = ref9.current(currentItem)
			end
			if current == nil then
				return
			end
			ref.current = current

			ref2.current = pager.getCurrentIndex(false)
			ref3.current = 0
			ref5.current = if FFlagMomentsNavigationEvent then mintViewId() else nil -- inferred equivalent call

			ref4.current = if ref14.current then os.clock() else nil

			if FFlagMomentsEndDwellWhenAppHidden and isAway(ref15.current) then -- inferred equivalent call
				ref4.current = nil
				ref15.current.pendingBegin = currentItem
				return
			end

			if ref14.current and ref10.current then
				ref10.current(currentItem)
			end
		end)
		return function()
			effect()
			flushView()
		end
	end, { pager, flushView })

	React.useEffect(function()
		if active then
			if FFlagMomentsFixRecommendationImpressionLifecycle and ref.current == nil then
				local currentItem = pager.getCurrentItem(false)
				if currentItem == nil then
					return
				end
				local current = ref9.current(currentItem)
				if current == nil then
					return
				end
				ref.current = current
				ref2.current = pager.getCurrentIndex(false)
				ref3.current = 0
				ref4.current = os.clock()
				if FFlagMomentsEndDwellWhenAppHidden and isAway(ref15.current) then -- inferred equivalent call
					ref4.current = nil
				end
				ref5.current = if FFlagMomentsNavigationEvent then mintViewId() else nil -- inferred equivalent call
			elseif ref.current ~= nil and ref4.current == nil then
				ref4.current = os.clock()
				if FFlagMomentsEndDwellWhenAppHidden and isAway(ref15.current) then -- inferred equivalent call
					ref4.current = nil
				end
			end
		elseif FFlagMomentsFixRecommendationImpressionLifecycle then
			flushView(ref13.current)
		elseif ref4.current ~= nil then
			ref3.current += os.clock() - ref4.current
			ref4.current = nil
		end
	end, { active, pager, flushView })

	if FFlagMomentsEndDwellWhenAppHidden then
		local getIsAway = data.getIsAway

		React.useEffect(function()
			if getIsAway == nil then
				return
			end
			local current = ref15.current
			local function beginView(p) -- 2 equivalent calls inferred from this helper
				if ref14.current and current.visible and ref10.current then
					ref10.current(p)
				end
			end
			local function openOnReturn()
				local pendingBegin = current.pendingBegin
				current.pendingBegin = nil

				if ref.current ~= nil then
					if ref4.current == nil and ref14.current then
						ref4.current = os.clock()
					end
					if pendingBegin ~= nil then
						beginView(pendingBegin) -- inferred equivalent call
					end
					return
				end
				local pager = current.pager
				local currentItem = pager.getCurrentItem(false)
				if currentItem == nil then
					return
				end
				local current2 = ref9.current(currentItem)
				if current2 == nil then
					return
				end

				ref.current = current2
				ref2.current = pager.getCurrentIndex(false)
				ref3.current = 0
				ref4.current = if ref14.current then os.clock() else nil
				ref5.current = if FFlagMomentsNavigationEvent then mintViewId() else nil -- inferred equivalent call
				beginView(currentItem) -- inferred equivalent call
			end
			local observeAway = require(parent.AppAttention.observeAway)
			return observeAway(getIsAway, {
				onLeave = function()
					flushView(NavigationDestinationType.Exit)
				end,
				onReturn = openOnReturn,
			})
		end, { getIsAway })
	end

	return {
		flushView = flushView,
		getViewId = function()
			return ref5.current
		end,
		noteUserStep = function(p: number, toIndex: number)
			local difference = toIndex - p
			if difference ~= 1 and difference ~= -1 then
				ref6.current = nil
				return
			end
			local current = ref.current
			ref6.current = {
				leftItemId = if current ~= nil then current.itemId else nil,
				toIndex = toIndex,
				destination = if difference == 1
					then NavigationDestinationType.NextMoment
					else NavigationDestinationType.PreviousMoment,
			}
		end,
	}
end

return useFeedTelemetry
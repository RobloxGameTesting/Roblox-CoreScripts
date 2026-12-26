local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local MomentsCommon = require(parent.MomentsCommon)

local useSignalState = SignalsReact.useSignalState

local FeedTypes = require(script.Parent.FeedTypes)
local immersiveChromeMachine = require(script.Parent.immersiveChromeMachine)
local GetImmersiveChromeStore = require(Moments.Stores.GetImmersiveChromeStore)
local navBarChromeAdapter = require(Moments.Utils.navBarChromeAdapter)
local GetFIntMomentsImmersiveHideAfterAdvances = require(Moments.Flags.GetFIntMomentsImmersiveHideAfterAdvances)
local GetFIntMomentsImmersiveShownDwellMs = require(Moments.Flags.GetFIntMomentsImmersiveShownDwellMs)
local GetFIntMomentsImmersiveHiddenCooldownMs = require(Moments.Flags.GetFIntMomentsImmersiveHiddenCooldownMs)
local GetFFlagMomentsPersistHeaderOnProfilePeek = require(Moments.Flags.GetFFlagMomentsPersistHeaderOnProfilePeek)
local FFlagMomentsHideNavBarOnScroll = require(Moments.Flags.FFlagMomentsHideNavBarOnScroll)

local Analytics = MomentsCommon.Analytics
local EventNames = Analytics.EventNames
local fireAnalyticsEvent = Analytics.fireAnalyticsEvent

local function defaultFireEvent(flag: boolean, trigger, index: number)
	local v = if flag then EventNames.MomentsChromeRestored else EventNames.MomentsChromeAutoHidden
	fireAnalyticsEvent(v, {
		trigger = trigger,
		index = tostring(index),
	})
end

local function useImmersiveChrome(data)
	local pager = data.pager
	local active = data.active
	local getActiveIsPlaying = data.getActiveIsPlaying
	local getIsScrolling = data.getIsScrolling
	local inputAllowed = data.inputAllowed
	local reducedMotion = data.reducedMotion
	local coveringOverlay = data.coveringOverlay == true

	local navBarChrome = if FFlagMomentsHideNavBarOnScroll then data.navBarChrome else nil
	local getDragTravel = if FFlagMomentsHideNavBarOnScroll then data.getDragTravel else nil

	local store = React.useMemo(function()
		return data.store or GetImmersiveChromeStore(false)
	end, {})

	local current = data.featureEnabledOverride == nil or data.featureEnabledOverride

	local ref = React.useRef(1)
	local ref2 = React.useRef(current)
	ref2.current = current
	local ref3 = React.useRef(data.fireEvent or defaultFireEvent)
	ref3.current = data.fireEvent or defaultFireEvent

	local ref4
	local ref5
	if FFlagMomentsHideNavBarOnScroll then
		ref4 = React.useRef(navBarChrome)

		ref5 = React.useRef(false)
	end
	if ref4 ~= nil then
		ref4.current = navBarChrome
	end

	local result = React.useMemo(function()
		local config = data.config or {
			hideAfterAdvances = data.hideAfterAdvances or GetFIntMomentsImmersiveHideAfterAdvances(),
			shownDwellMs = GetFIntMomentsImmersiveShownDwellMs(),
			hiddenCooldownMs = GetFIntMomentsImmersiveHiddenCooldownMs(),
		}
		if navBarChrome ~= nil then
			config = table.clone(config)
			config.hideAwayFromPausedItem = true
		end
		local now = data.now or function(): number
			return os.clock() * 1000
		end
		return immersiveChromeMachine(config, {
			now = now,
			setChromeVisible = function(visible: boolean, chromeVisible)
				store.setChromeVisible(visible)

				local current = if ref4 ~= nil then ref4.current else nil
				if current ~= nil and (visible or chromeVisible ~= "force") then
					current.setVisible(visible)
				end
				if ref2.current then
					ref3.current(visible, chromeVisible, ref.current)
				end
			end,
		})
	end, {})

	React.useEffect(function()
		local effect = Signals.createEffect(function(p)
			local count = pager.getCount(p)
			local currentIndex = pager.getCurrentIndex(p)
			local activeIsPlaying = getActiveIsPlaying(p)
			local isScrolling = getIsScrolling(p)
			ref.current = currentIndex

			result.setCount(count)
			result.onActiveUpdate(currentIndex, activeIsPlaying, isScrolling)

			if ref5 ~= nil and ref5.current and not isScrolling then
				ref5.current = false
				local current = if ref4 ~= nil then ref4.current else nil
				if current ~= nil and result.isVisible() then
					current.setVisible(true)
				end
			end
		end)
		return effect
	end, { pager, getActiveIsPlaying, getIsScrolling, result })

	local signalState = useSignalState(store.getOverlayCovering)

	local fFlagMomentsPersistHeaderOnProfilePeek = GetFFlagMomentsPersistHeaderOnProfilePeek()

	local forceHide = if fFlagMomentsPersistHeaderOnProfilePeek then coveringOverlay else signalState or coveringOverlay
	local ref6 = React.useRef(false)

	React.useEffect(
		function()
			if fFlagMomentsPersistHeaderOnProfilePeek then
				if signalState and not active then
					ref6.current = true
				elseif active then
					ref6.current = false
				end
			end

			local flag = not active and not (fFlagMomentsPersistHeaderOnProfilePeek and ref6.current)
			local v = navBarChrome == nil and (not inputAllowed or reducedMotion)
			local v2 = flag or v or not current
			result.setForceShow(v2 and not (signalState or coveringOverlay))
			result.setForceHide(forceHide)
		end,
		{
			active,
			inputAllowed,
			reducedMotion,
			current,
			signalState,
			coveringOverlay,
			forceHide,
			fFlagMomentsPersistHeaderOnProfilePeek,
			navBarChrome,
			result,
		}
	)

	React.useEffect(function()
		store.setRevealHandler(result.reveal)
		return function()
			store.setRevealHandler(nil)
		end
	end, { store, result })

	React.useEffect(function()
		return function()
			store.setChromeVisible(true)
		end
	end, { store })

	if FFlagMomentsHideNavBarOnScroll then
		React.useEffect(function()
			if navBarChrome == nil or getDragTravel == nil then
				return nil
			end
			local flag = false
			local willHideOnNextAdvance = false
			local y = 0
			return Signals.createEffect(function(p)
				local dragTravel = getDragTravel(p)
				if dragTravel == Vector2.zero then
					flag = false
					willHideOnNextAdvance = false
					return
				end
				if not flag then
					local x = math.abs(dragTravel.X)
					local y2 = math.abs(dragTravel.Y)
					if x <= 10 and y2 <= 10 then
						return
					end
					flag = true
					willHideOnNextAdvance = dragTravel.Y < 0 and x < y2 and result.willHideOnNextAdvance()
					y = dragTravel.Y
					return
				end
				if not willHideOnNextAdvance then
					return
				end
				local y2 = dragTravel.Y - y
				y = dragTravel.Y
				if y2 ~= 0 then
					if ref5 ~= nil then
						ref5.current = true
					end
					navBarChrome.followDrag(y2)
				end
			end)
		end, { navBarChrome, getDragTravel, result })

		local ref7 = React.useRef(active)

		React.useEffect(function()
			local current = ref7.current
			ref7.current = active
			if navBarChrome ~= nil and active and not current then
				result.reveal()
			end
		end, { active, navBarChrome, result })

		React.useEffect(function()
			if navBarChrome == nil then
				return nil
			end
			return function()
				navBarChrome.dispose()
			end
		end, { navBarChrome })
	end
end

return useImmersiveChrome
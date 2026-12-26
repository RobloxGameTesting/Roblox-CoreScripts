local SocialCarousel = script:FindFirstAncestor("SocialCarousel")
local parent = SocialCarousel.Parent

local Signals = require(parent.Signals)

local createSignal = Signals.createSignal

local function createMarqueeSessionStore()
	local signal, fn = createSignal({})
	local signal2, fn2 = createSignal(0)
	local currentScroll
	local heldScroll
	local isScrollHeld = false
	local count = 0

	local function notifyHomeFocused()
		fn2(signal2(false) + 1)
	end

	local function setCurrentScroll(tileId: string, offset: number)
		currentScroll = {
			tileId = tileId,
			offset = offset,
		}
		if isScrollHeld then
			heldScroll = currentScroll
		end
	end

	local function clearCurrentScroll(tileId: string)
		if currentScroll ~= nil and currentScroll.tileId == tileId then
			currentScroll = nil
		end
		if heldScroll ~= nil and heldScroll.tileId == tileId then
			heldScroll = nil
		end
	end

	local function holdCurrentScroll()
		isScrollHeld = true
		if currentScroll ~= nil then
			heldScroll = currentScroll
		end
	end

	local function discardHeldScroll() -- 1 equivalent call inferred from this helper
		isScrollHeld = false
		heldScroll = nil
	end

	local function reset()
		fn({})
		currentScroll = nil
		discardHeldScroll() -- inferred equivalent call
	end

	return {
		getLoopsRemaining = signal,
		getHomeFocusVersion = signal2,
		notifyHomeFocused = notifyHomeFocused,
		reset = reset,
		setCurrentScroll = setCurrentScroll,
		getCurrentScroll = function()
			return currentScroll
		end,
		clearCurrentScroll = clearCurrentScroll,
		holdCurrentScroll = holdCurrentScroll,
		getHeldScroll = function()
			return heldScroll
		end,
		discardHeldScroll = discardHeldScroll,
		isScrollHeld = function()
			return isScrollHeld
		end,
		beginMount = function()
			count += 1
			return count
		end,
		isCurrentMount = function(p: number): boolean
			return count == p
		end,
	}
end

return createMarqueeSessionStore
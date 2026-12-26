local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local MomentsTypes = require(parent.MomentsTypes)
local Signals = require(parent.Signals)

local createMomentStore = require(Moments.Components.Feed.Items.Moment.createMomentStore)

local createSignal = Signals.createSignal

local function createPostInsightsPageStore()
	local signal, fn = createSignal(false)

	local signal2, fn2 = createSignal(nil)

	local function open(p)
		fn2(p)
		fn(true)
	end

	local function close()
		fn(false)
	end

	local function reset()
		fn(false)
		fn2(nil)
	end

	return {
		getIsOpen = signal,
		getContext = signal2,
		open = open,
		close = close,
		reset = reset,
	}
end

return createPostInsightsPageStore
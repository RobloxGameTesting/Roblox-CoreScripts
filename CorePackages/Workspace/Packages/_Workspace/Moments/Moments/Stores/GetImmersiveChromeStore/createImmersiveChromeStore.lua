local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Signals = require(parent.Signals)

local createSignal = Signals.createSignal

local function createImmersiveChromeStore()
	local signal, fn = createSignal(true)

	local currentRevealHandler

	local signal2, fn2 = createSignal(false)

	local function setChromeVisible(chromeVisible: boolean)
		fn(chromeVisible)
	end

	local function setOverlayCovering(overlayCovering: boolean)
		fn2(overlayCovering)
	end

	local function setRevealHandler(revealHandler)
		currentRevealHandler = revealHandler
	end

	local function revealChrome()
		if currentRevealHandler ~= nil then
			currentRevealHandler()
		else
			fn(true)
		end
	end

	return {
		getChromeVisible = signal,
		setChromeVisible = setChromeVisible,
		revealChrome = revealChrome,
		setRevealHandler = setRevealHandler,
		getOverlayCovering = signal2,
		setOverlayCovering = setOverlayCovering,
	}
end

return createImmersiveChromeStore
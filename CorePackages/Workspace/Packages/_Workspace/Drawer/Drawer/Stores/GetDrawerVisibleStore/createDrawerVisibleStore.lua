local Drawer = script:FindFirstAncestor("Drawer")
local parent = Drawer.Parent
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local SharedFlags = require(parent.SharedFlags)
local FFlagEnableDrawerAnimatingHook = SharedFlags.FFlagEnableDrawerAnimatingHook

local function createDrawerVisibleStore()
	local signal, fn = Signals.createSignal(false)
	local signal2, setDrawerShouldMount = Signals.createSignal(false)

	local function useDrawerVisible()
		return SignalsReact.useSignalState(signal)
	end

	local function useDrawerShouldMount()
		return SignalsReact.useSignalState(signal2)
	end

	local function setDrawerVisible(flag: boolean)
		fn(flag)
		if flag then
			setDrawerShouldMount(true)
		end
	end

	local signal3, setDrawerAnimating, useDrawerAnimating
	if FFlagEnableDrawerAnimatingHook then
		signal3, setDrawerAnimating = Signals.createSignal(false)
		useDrawerAnimating = function()
			return SignalsReact.useSignalState(signal3)
		end
	end

	return {
		getDrawerVisible = signal,
		getDrawerAnimating = signal3,
		setDrawerVisible = setDrawerVisible,
		setDrawerShouldMount = setDrawerShouldMount,
		setDrawerAnimating = setDrawerAnimating,
		useDrawerVisible = useDrawerVisible,
		useDrawerShouldMount = useDrawerShouldMount,
		useDrawerAnimating = useDrawerAnimating,
	}
end

return createDrawerVisibleStore
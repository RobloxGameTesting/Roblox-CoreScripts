local AppBlox = script:FindFirstAncestor("AppBlox")
local parent = AppBlox.Parent

local React = require(parent.React)
local Cryo = require(parent.Cryo)
local Display = require(parent.Display)
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector
local useSignalState = require(parent.SignalsReact).useSignalState

local function FullscreenFrame(options, ref)
	local result = useSelector(function(p)
		return p.GlobalGuiInset
	end)
	local signalState = useSignalState(Display.GetDisplayStore().getDeviceSafePadding)

	local joined = Cryo.Dictionary.join({
		Position = UDim2.new(0, -result.left - signalState.left, 0, -result.top - signalState.top),
		Size = UDim2.new(
			1,
			result.left + result.right + signalState.left + signalState.right,
			1,
			result.top + result.bottom + signalState.top + signalState.bottom
		),
		BackgroundTransparency = 1,
		ref = ref,
	}, options or {})

	return React.createElement("Frame", joined)
end

return React.forwardRef(FullscreenFrame)
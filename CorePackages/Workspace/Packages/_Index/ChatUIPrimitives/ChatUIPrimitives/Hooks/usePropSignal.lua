local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)

local useStableSignal = require(script.Parent.useStableSignal)

local function usePropSignal(p)
	local stableSignal, fn = useStableSignal(p)
	React.useEffect(function()
		if stableSignal(false) ~= p then
			fn(p)
		end
	end, { p, stableSignal, fn })
	return stableSignal
end

return usePropSignal
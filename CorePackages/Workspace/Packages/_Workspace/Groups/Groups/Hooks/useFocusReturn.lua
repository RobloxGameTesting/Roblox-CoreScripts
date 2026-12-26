local Groups = script:FindFirstAncestor("Groups")
local parent = Groups.Parent
local React = require(parent.React)
local Signals = require(parent.Signals)

local function useFocusReturn(current: boolean?)
	local ref = React.useRef(current)

	local result = React.useState(function()
		local signal, set = Signals.createSignal(0)
		return { get = signal, set = set }
	end)
	React.useEffect(function()
		if current == true and ref.current == false then
			result.set(result.get(false) + 1)
		end
		ref.current = current
	end, { current, result })
	return result.get
end

return useFocusReturn
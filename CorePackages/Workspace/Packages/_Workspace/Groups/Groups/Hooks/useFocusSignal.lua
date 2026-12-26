local Groups = script:FindFirstAncestor("Groups")
local parent = Groups.Parent
local React = require(parent.React)
local Signals = require(parent.Signals)

local function useFocusSignal(flag: boolean?)
	local result = React.useState(function()
		local signal, set = Signals.createSignal(flag ~= false)
		return { get = signal, set = set }
	end)
	React.useEffect(function()
		result.set(flag ~= false)
	end, { flag, result })
	return result.get
end

return useFocusSignal
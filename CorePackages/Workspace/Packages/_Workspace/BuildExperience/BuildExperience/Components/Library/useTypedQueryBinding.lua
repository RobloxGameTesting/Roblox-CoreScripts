local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)

local function useTypedQueryBinding(value: string?)
	local state, setState = React.useBinding(value or "")
	local ref = React.useRef({})

	React.useEffect(function()
		local v = value or ""
		local current = ref.current
		local index = table.find(current, v)
		if index ~= nil then
			for _ = 1, index do
				table.remove(current, 1)
			end
			return
		end
		table.clear(current)
		if state:getValue() ~= v then
			setState(v)
		end
	end, { value })

	local callback = React.useCallback(function(p: string)
		table.insert(ref.current, p)
		setState(p)
	end, { setState })

	return state, callback
end

return useTypedQueryBinding
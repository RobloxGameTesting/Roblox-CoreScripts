local parent = script:FindFirstAncestor("Components").Parent
local parent2 = parent.Parent
local React = require(parent2.React)

local function onHover()
	warn("Wrap the component using HoverContext with a HoverContext.Provider element")
end

local context = React.createContext({
	registerOnHoverCallback = onHover,
	onHover = onHover,
})

function useHoverContext(p)
	local context2 = React.useContext(context)
	local state, setState = React.useState(false)

	React.useEffect(function()
		context2.registerOnHoverCallback(p, setState)
	end, {})

	local callback = React.useCallback(function(flag: boolean)
		context2.onHover(p, flag)
	end, { p })

	return state, callback
end

function Provider(props)
	local ref = React.useRef({})
	local onHover2 = React.useCallback(function(key, p)
		if not ref.current[key] then
			return
		end
		for _, fn in ref.current[key] do
			fn(p)
		end
	end, {})

	local registerOnHoverCallback = React.useCallback(function(key, p)
		local list = ref.current[key]
		if list then
			table.insert(list, p)
		else
			ref.current[key] = { p }
		end
	end, {})

	return React.createElement(
		context.Provider,
		{ value = { onHover = onHover2, registerOnHoverCallback = registerOnHoverCallback } },
		props.children
	)
end

return {
	useHoverContext = useHoverContext,
	Provider = Provider,
}
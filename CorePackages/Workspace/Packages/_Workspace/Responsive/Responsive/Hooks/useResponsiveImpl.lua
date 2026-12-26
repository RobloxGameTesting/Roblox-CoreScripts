local Responsive = script:FindFirstAncestor("Responsive")
local parent = Responsive.Parent
local React = require(parent.React)
local Responsive2 = require(script.Parent.Parent.Responsive)
local ContainerRef = require(script.Parent.Parent.Context.ContainerRef)

local defineFastFlag = game:DefineFastFlag("LuaAppResponsiveFixHookDeps", false)

function id(p)
	return p
end

function useResponsiveImpl(value, p, p2: string?)
	local fn = if typeof(value) == "function" then value else id

	local containerRef = React.useContext(ContainerRef)
	local state, setState = React.useState(fn(Responsive2.DefaultKey))
	local ref = React.useRef("")
	local ref2 = React.useRef({ Key = Responsive2.DefaultKey })

	local set
	if typeof(value) == "table" then
		set = {}
		for _, key in value do
			set[key] = true
		end
	end

	React.useEffect(
		function()
			if containerRef and containerRef.current then
				local result = Responsive2.bindContainer(containerRef.current, p)
				local connection = result:connect(function()
					local current = result:currentKey(p2)
					if set then
						if set[current] or ref.current and set[ref.current] then
							ref2.current = result:currentRule(p2)
							setState(current)
						end
					else
						ref2.current = result:currentRule(p2)
						setState(fn(current))
					end
					ref.current = current
				end)

				ref2.current = result:currentRule(p2)
				local current = result:currentKey(p2)
				setState(fn(current))
				ref.current = current

				return function()
					connection:disconnect()
					result:destroy()
				end
			end
			return function() end
		end,
		{
			containerRef,
			containerRef and containerRef.current or false,
			if defineFastFlag then p else nil,
			if defineFastFlag then p2 else nil,
		}
	)

	return state, ref2.current
end

return useResponsiveImpl
local parent = script.Parent.Parent
local parent2 = parent.Parent
local React = require(parent2.React)
local useEffect = React.useEffect

function usePingLazyRenderResizing(p, p2)
	useEffect(function()
		if p.current then
			local _absoluteSize = p.current.AbsoluteSize
		end
	end, { p2 })
end

return usePingLazyRenderResizing
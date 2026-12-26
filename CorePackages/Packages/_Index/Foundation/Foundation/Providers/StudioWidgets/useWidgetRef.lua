local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)
local useEffect = React.useEffect
local useRef = React.useRef

local StudioUri = require(Foundation.Utility.Plugin.StudioUri)

local useWidgetsContext = require(script.Parent.useWidgetsContext)

local function useWidgetRef(name, p)
	local widgetsContext = useWidgetsContext()
	local ref = useRef(nil)
	local v = p or ref

	local str = StudioUri.toString(name)

	useEffect(function()
		local current = v.current
		if not current then
			return
		end
		if name and typeof(current) == "Instance" then
			widgetsContext.register(name, current)
			return function()
				widgetsContext.deregister(name, current)
			end
		end
		return nil
	end, { str, v.current, name, widgetsContext.register, widgetsContext.deregister })

	return v
end

return useWidgetRef
local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local StudioUri = require(Foundation.Utility.Plugin.StudioUri)
local usePlugin = require(Foundation.Providers.Plugin.usePlugin)
local useWidgetRef = require(script.Parent.useWidgetRef)
local useWidgetsContext = require(script.Parent.useWidgetsContext)

local function useUniqueWidget(p)
	local Plugin = usePlugin()
	if Plugin == nil then
		error("useUniqueWidget must be used within a Plugin context")
	end

	local widgetsContext = useWidgetsContext()
	local result = React.useMemo(function()
		return StudioUri.wrap(Plugin:GetUri())
	end, { Plugin })

	local ref = React.useRef(nil)
	if ref.current == nil then
		if p and p.id then
			ref.current = p.id
		else
			ref.current = widgetsContext.nextId()
		end
	end

	local uri = React.useMemo(function()
		return StudioUri.join(result, {
			Category = "Actions",
			ItemId = ref.current,
		})
	end, { result, ref.current })

	local ref2 = useWidgetRef(uri, p and p.forwardRef)

	return {
		ref = ref2,
		uri = uri,
	}
end

return useUniqueWidget
local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local Dash = require(parent.Dash)
local React = require(parent.React)

local ColorNamespace = require(Foundation.Enums.ColorNamespace)
local CursorContext = require(script.Parent.CursorContext)
local KeyUtilities = require(script.Parent.KeyUtilities)
local PresentationContext = require(Foundation.Providers.Style.PresentationContext)
local Types = require(Foundation.Components.Types)
local useTokens = require(Foundation.Providers.Style.useTokens)
local usePresentationContext = PresentationContext.usePresentationContext

local function useCursor(data)
	local tokens = useTokens()
	local presentationContext = usePresentationContext()
	local v = if presentationContext.colorNamespace then presentationContext.colorNamespace else ColorNamespace.Color

	local cursor = React.useContext(CursorContext)
	local refCache = cursor.refCache
	local setMountedCursors = cursor.setMountedCursors

	local result = React.useMemo(function()
		if typeof(data) == "table" then
			return KeyUtilities.encodeKey(
				tokens,
				data.radius,
				data.offset,
				data.borderWidth,
				v
			)
		end
		if data == nil then
			return KeyUtilities.encodeKey(tokens, nil, nil, nil, v)
		end
		return KeyUtilities.encodeCursorTypeKey(data, v)
	end, { data, tokens, v })

	React.useEffect(function()
		setMountedCursors(function(dict)
			if dict[result] == nil then
				return Dash.join(dict, { [result] = true })
			end
			return dict
		end)
	end, { result })

	return refCache[result]
end

return useCursor
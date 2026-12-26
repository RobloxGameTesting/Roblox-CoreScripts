local CoreGui = game:GetService("CoreGui")
local FocusNavigationUtils = script:FindFirstAncestor("FocusNavigationUtils")
local parent = FocusNavigationUtils.Parent
local React = require(parent.React)
local UIBlox = require(parent.UIBlox)
local useCursor = UIBlox.App.SelectionCursor.useCursor
local useDesignTokens = require(parent.Style).useDesignTokens

local function useGlobalDefaultSelectionCursor()
	local designTokens = useDesignTokens(function(p)
		return {
			width = p.Size.Size_50,
			radius = UDim.new(0, p.Radius.Medium),
			offset = p.Size.Size_50,
		}
	end)

	local cursor = useCursor(designTokens.radius, designTokens.offset, designTokens.width)
	local current = if cursor then cursor.current else nil

	React.useEffect(function()
		if CoreGui.SelectionImageObject == nil and current ~= nil then
			CoreGui.SelectionImageObject = current

			return function()
				CoreGui.SelectionImageObject = nil
			end
		end
		return nil
	end, { current })
end

return useGlobalDefaultSelectionCursor
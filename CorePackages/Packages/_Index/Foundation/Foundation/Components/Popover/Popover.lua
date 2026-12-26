local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local withDefaults = require(Foundation.Utility.withDefaults)

local PopoverContext = require(script.Parent.PopoverContext)

local StudioUri = require(Foundation.Utility.Plugin.StudioUri)
local Types = require(Foundation.Components.Types)

local v = { testId = "--foundation-popover" }

local function Popover(p)
	local result = withDefaults(p, v)
	local anchor, setAnchor = React.useState(nil)
	local anchorUri, setAnchorUri = React.useState(nil)

	local value = React.useMemo(function()
		return {
			anchor = anchor,
			setAnchor = setAnchor,
			anchorUri = anchorUri,
			setAnchorUri = setAnchorUri,
			isOpen = result.isOpen,
			testId = result.testId,
		}
	end, { anchor, anchorUri, result.isOpen, result.testId })

	return React.createElement(PopoverContext.Provider, { value = value }, result.children)
end

return Popover
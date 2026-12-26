local SocialCommon = script:FindFirstAncestor("SocialCommon")
local parent = SocialCommon.Parent

local React = require(parent.React)
local ReactUtils = require(parent.ReactUtils)
local useToggleState = ReactUtils.useToggleState

local Foundation = require(parent.Foundation)

local function useDropdownMenuControls(p)
	local toggleState = useToggleState(false)
	local enabled = toggleState.enabled
	local enable = toggleState.enable
	local disable = toggleState.disable

	local callback = React.useCallback(function()
		if enabled then
			disable()
		else
			enable()
		end
	end, { enabled, enable, disable })
	local toggle = toggleState.toggle or callback

	local ref = React.useRef(nil)

	local items = React.useMemo(function()
		local menuItems = {}
		for _, menuItem in p.menuItems do
			if menuItem then
				table.insert(menuItems, menuItem)
			end
		end
		return menuItems
	end, p.menuItems)

	return {
		isOpen = enabled,
		open = enable,
		close = disable,
		toggle = toggle,
		anchorRef = ref,
		items = items,
		iconVisible = #items > 0,
	}
end

return useDropdownMenuControls
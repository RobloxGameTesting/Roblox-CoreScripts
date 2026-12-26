local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local React = require(parent.React)
local MomentSearchProvider = require(Moments.Components.MomentSearch.MomentSearchProvider)

local function useMomentsSearchSession()
	local momentSearchProvider = React.useContext(MomentSearchProvider)
	local isOpen, setIsOpen = React.useState(false)
	local callback = React.useCallback(function()
		setIsOpen(true)
	end, {})
	local onClose = React.useCallback(function()
		setIsOpen(false)
	end, {})

	return {
		isOpen = isOpen,
		onSearch = if momentSearchProvider ~= nil then callback else nil,
		onClose = onClose,
		provider = momentSearchProvider,
	}
end

return useMomentsSearchSession
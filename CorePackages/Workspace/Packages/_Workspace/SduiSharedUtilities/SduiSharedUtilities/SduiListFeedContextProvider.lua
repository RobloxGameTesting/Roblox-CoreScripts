local SduiSharedUtilities = script:FindFirstAncestor("SduiSharedUtilities")
local parent = SduiSharedUtilities.Parent

local React = require(parent.React)
local AppPageShell = require(parent.AppPageShell)

local SduiFeedContext = require(SduiSharedUtilities.SduiFeedContext)

local function SduiListFeedContextProvider(props)
	local page = React.useContext(AppPageShell.PageContext)
	return React.createElement(SduiFeedContext.Provider, { value = page }, props.children)
end

return SduiListFeedContextProvider
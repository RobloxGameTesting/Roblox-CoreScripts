local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local React = require(parent.React)

local parentModule = require(script.Parent)
local ClientSettingsUtility = require(script.Parent.ClientSettingsUtility)

return function(p)
	local context = React.useContext(parentModule)

	local state, setState = React.useState({
		BackgroundColor3 = ClientSettingsUtility.getBackgroundColor(p, context),
		BackgroundTransparency = ClientSettingsUtility.getBackgroundTransparency(p, context),
	})

	React.useEffect(function()
		setState({
			BackgroundColor3 = ClientSettingsUtility.getBackgroundColor(p, context),
			BackgroundTransparency = ClientSettingsUtility.getBackgroundTransparency(p, context),
		})
	end, { p, context })

	return state
end
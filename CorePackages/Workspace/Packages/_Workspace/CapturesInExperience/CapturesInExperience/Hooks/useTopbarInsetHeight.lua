local parent = script.Parent.Parent
local parent2 = parent.Parent

local GuiService = game:GetService("GuiService")

local React = require(parent2.React)

return function()
	local state, setState = React.useState(GuiService.TopbarInset.Height)

	React.useEffect(function()
		local topbarInsetChangedConnection = GuiService:GetPropertyChangedSignal("TopbarInset")
			:Connect(function()
				setState(GuiService.TopbarInset.Height)
			end)

		return function()
			topbarInsetChangedConnection:Disconnect()
		end
	end, {})

	return state
end
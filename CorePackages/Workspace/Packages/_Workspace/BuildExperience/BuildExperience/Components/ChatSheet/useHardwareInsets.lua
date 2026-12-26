local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local GuiService = game:GetService("GuiService")
local React = require(parent.React)

local function getHardwareSafeAreaInsets()
	local insetArea = GuiService:GetInsetArea(Enum.ScreenInsets.DeviceSafeInsets)
	local guiServiceInsetArea = GuiService:GetInsetArea(Enum.ScreenInsets.None)

	return {
		left = insetArea.Min.X - guiServiceInsetArea.Min.X,
		top = insetArea.Min.Y - guiServiceInsetArea.Min.Y,
		right = guiServiceInsetArea.Max.X - insetArea.Max.X,
		bottom = guiServiceInsetArea.Max.Y - insetArea.Max.Y,
	}
end

local function useHardwareInsets(instance)
	local state, setState = React.useState(getHardwareSafeAreaInsets)

	React.useEffect(function()
		local absoluteSizeChangedConnection

		if instance then
			absoluteSizeChangedConnection = instance:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
				setState(function(data)
					local hardwareSafeAreaInsets = getHardwareSafeAreaInsets()

					if
						hardwareSafeAreaInsets.bottom ~= data.bottom
						or hardwareSafeAreaInsets.top ~= data.top
						or hardwareSafeAreaInsets.left ~= data.left
						or hardwareSafeAreaInsets.right ~= data.right
					then
						return hardwareSafeAreaInsets
					end
					return data
				end)
			end)
		end

		return function()
			if absoluteSizeChangedConnection then
				absoluteSizeChangedConnection:Disconnect()
			end
		end
	end, { instance })

	return state
end

return useHardwareInsets
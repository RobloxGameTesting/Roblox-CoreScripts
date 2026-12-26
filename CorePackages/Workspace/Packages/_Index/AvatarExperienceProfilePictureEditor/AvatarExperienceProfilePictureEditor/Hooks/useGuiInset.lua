local AvatarExperienceProfilePictureEditor = script:FindFirstAncestor("AvatarExperienceProfilePictureEditor")
local parent = AvatarExperienceProfilePictureEditor.Parent
local Display = require(parent.Display)

local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")

local React = require(parent.React)

local function computeGuiInset()
	local shouldUseDeviceSafeInsets = Display.shouldUseDeviceSafeInsets
	local topLeftInset, bottomRightInset = GuiService:GetGuiInset()
	local y = UserInputService.BottomBarSize.Y
	local bottom = GuiService:GetSafeZoneOffsets().bottom

	return {
		top = if shouldUseDeviceSafeInsets then 0 else UserInputService.StatusBarSize.Y,
		left = topLeftInset.X,
		right = bottomRightInset.X,
		bottom = if y == 0 then bottom else y,
	}
end

local function useGuiInset()
	local state, setState = React.useState(computeGuiInset)

	React.useEffect(function()
		local function updateGuiInset()
			setState(computeGuiInset())
		end

		local connections = {
			GuiService.SafeZoneOffsetsChanged:Connect(updateGuiInset),
			UserInputService:GetPropertyChangedSignal("StatusBarSize"):Connect(updateGuiInset),
			UserInputService:GetPropertyChangedSignal("BottomBarSize"):Connect(updateGuiInset),
			UserInputService:GetPropertyChangedSignal("RightBarSize"):Connect(updateGuiInset),
		}

		return function()
			for _, connection in connections do
				connection:Disconnect()
			end
		end
	end, {})

	return state
end

return {
	useGuiInset = useGuiInset,
	computeGuiInset = computeGuiInset,
}
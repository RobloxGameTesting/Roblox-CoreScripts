local UserSearch = script:FindFirstAncestor("UserSearch")
local parent = UserSearch.Parent
local React = require(parent.React)

local UIBlox = require(parent.UIBlox)
local ImageSetButton = UIBlox.Core.ImageSet.ImageSetButton
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local useStyle = UIBlox.Core.Style.useStyle

local useSearchTileButtons = require(script.Parent.Parent.UserSearchTile.useSearchTileButtons)

return function(p)
	local style = useStyle()
	local searchTileButtonProps = p.searchTileButtonProps
	local imageColor = searchTileButtonProps.imageColor or style.Theme.SystemPrimaryContent.Color
	local backgroundColor = searchTileButtonProps.backgroundColor or style.Theme.SystemPrimaryDefault.Color

	return React.createElement(ImageSetButton, {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = backgroundColor,
		BackgroundTransparency = if searchTileButtonProps.isDisabled
			then style.Theme.Overlay.Transparency
			else style.Theme.SystemPrimaryDefault.Transparency,
		[React.Event.Activated] = searchTileButtonProps.onActivated,
	}, {
		UICorner = React.createElement("UICorner", { CornerRadius = UDim.new(0.5, 0) }),
		Layout = React.createElement("UIListLayout", {
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
		}),
		Icon = React.createElement(ImageSetLabel, {
			Size = UDim2.new(0, style.Tokens.Size.Size_350, 0, style.Tokens.Size.Size_350),
			BackgroundTransparency = 1,
			Image = searchTileButtonProps.icon,
			ImageColor3 = imageColor,
			ImageTransparency = if searchTileButtonProps.isDisabled
				then style.Theme.Overlay.Transparency
				else style.Theme.SystemPrimaryContent.Transparency,
		}),
	})
end
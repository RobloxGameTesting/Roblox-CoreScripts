local CorePackages = game:GetService("CorePackages")

local CoreGui = game:GetService("CoreGui")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")

local ShareGame = RobloxGui.Modules.Settings.Pages.ShareGame
local RectangleButton = require(ShareGame.Components.RectangleButton)
local IconButton = require(ShareGame.Components.IconButton)
local Roact = require(CorePackages.Packages.Roact)

local Constants = require(ShareGame.Constants)
local ShareGameIcons = require(RobloxGui.Modules.Settings.Pages.ShareGame.Spritesheets.ShareGameIcons)
local Theme = require(RobloxGui.Modules.Settings.Theme)

local getTranslator = require(ShareGame.getTranslator)
local translator = getTranslator()

local BackButton = Roact.PureComponent:extend("BackButton")
BackButton.IconType = {
	Arrow = "Arrow",
	Cross = "Cross",
	None = "None",
}
BackButton.defaultProps = { iconType = BackButton.IconType.None }

local byIconType = {
	[BackButton.IconType.Arrow] = "back",
	[BackButton.IconType.Cross] = "cross",
}

local function fn(props)
	local iconType = props.iconType
	local visible = props.visible
	local anchorPoint = props.anchorPoint
	local position = props.position
	local size = props.size
	local zIndex = props.zIndex
	local onClick = props.onClick

	local entry = byIconType[iconType]
	if entry then
		local imagePath = ShareGameIcons:GetImagePath()
		local frame = ShareGameIcons:GetFrame(entry)

		return Roact.createElement(IconButton, {
			visible = visible,
			anchorPoint = anchorPoint,
			position = position,
			size = size,
			zIndex = zIndex,
			onClick = onClick,
			iconHorizontalAlignment = Enum.HorizontalAlignment.Left,
			iconSpritePath = imagePath,
			iconSpriteFrame = frame,
		})
	end
end

function BackButton:render()
	local iconType = self.props.iconType
	local zIndex = self.props.zIndex

	if iconType == BackButton.IconType.None then
		return Roact.createElement(RectangleButton, self.props, {
			TextLabel = Roact.createElement("TextLabel", {
				Position = UDim2.new(0.5, 0, 0.5, 0),
				Text = translator:FormatByKey("Feature.SettingsHub.Action.InviteFriendsBack"),
				TextSize = Theme.textSize(24, "BackButton"),
				TextColor3 = Constants.Color.WHITE,
				Font = Theme.font(Enum.Font.SourceSansSemibold, "BackButton"),
				ZIndex = zIndex,
			}),
		})
	end
	return fn(self.props)
end

return BackButton
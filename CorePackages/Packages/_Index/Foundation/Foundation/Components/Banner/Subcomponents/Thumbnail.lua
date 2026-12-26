local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local BuilderIcons = require(parent.BuilderIcons)
local React = require(parent.React)

local Avatar = require(Foundation.Components.Avatar)
local Icon = require(Foundation.Components.Icon)
local Image = require(Foundation.Components.Image)
local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)
local useTokens = require(Foundation.Providers.Style.useTokens)

local AvatarSize = require(Foundation.Enums.AvatarSize)
local CardDensity = require(Foundation.Enums.CardDensity)
local IconSize = require(Foundation.Enums.IconSize)
local UserPresence = require(Foundation.Enums.UserPresence)

local function Thumbnail(props)
	local tokens = useTokens()
	local size_ = if props.density == CardDensity.Compact then tokens.Size.Size_1200 else tokens.Size.Size_1600
	local thumbnail = props.thumbnail

	local content
	if thumbnail.type == "Avatar" then
		content = React.createElement(Avatar, {
			userId = thumbnail.userId,
			size = if props.density == CardDensity.Compact then AvatarSize.Large else AvatarSize.XLarge,
			userPresence = thumbnail.userPresence,
			testId = `{props.testId}--thumbnail-avatar`,
		})
	elseif thumbnail.type == "Image" then
		content = React.createElement(Image, {
			Image = thumbnail.image,
			ScaleType = Enum.ScaleType.Crop,
			tag = "size-full radius-medium",
			testId = `{props.testId}--thumbnail-image`,
		})
	elseif thumbnail.type == "Icon" then
		content = React.createElement(Icon, {
			name = if typeof(thumbnail.icon) == "table" then thumbnail.icon.name else thumbnail.icon,
			variant = if typeof(thumbnail.icon) == "table" then thumbnail.icon.variant else nil,

			size = IconSize.Large,
			testId = `{props.testId}--thumbnail-icon`,
		})
	else
		content = React.createElement(View, {
			tag = "align-x-center align-y-center size-full clip",
			testId = `{props.testId}--thumbnail-slot`,
		}, thumbnail.children)
	end

	return React.createElement(View, {
		tag = "align-x-center align-y-center",
		Size = UDim2.fromOffset(size_, size_),
		LayoutOrder = props.LayoutOrder,
		testId = `{props.testId}--thumbnail`,
	}, { Content = content })
end

return Thumbnail
local GameTile = script:FindFirstAncestor("GameTile")

local parent = GameTile.Parent
local React = require(parent.React)
local UIBlox = require(parent.UIBlox)
local useStyle = UIBlox.Core.Style.useStyle
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local StyledTextLabel = UIBlox.App.Text.StyledTextLabel
local useLocalization = require(parent.Localization).Hooks.useLocalization
local UserLib = require(parent.UserLib)
local Constants = UserLib.Utils.Constants
local getRbxthumbWithTypeSizeAndOptions = UserLib.Utils.getRbxthumbWithTypeSizeAndOptions

local function fn(style)
	return React.createElement(React.Fragment, nil, {
		Corner = React.createElement("UICorner", { CornerRadius = UDim.new(0, 8) }),
		Border = React.createElement("UIStroke", {
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Color = style.Theme.BackgroundUIDefault.Color,
			Transparency = style.Theme.BackgroundUIDefault.Transparency,
			Thickness = 2,
		}),
	})
end

local function fn2(friends, style)
	local children = {}

	if friends then
		local text = 0

		for _, friend in pairs(friends) do
			text += 1
			local text2 = tostring(friend)

			if text <= 3 then
				local rbxthumb = getRbxthumbWithTypeSizeAndOptions(text2, Constants.RbxthumbTypes.AvatarHeadShot, 100)

				children["mini_avatar_" .. text2] = React.createElement(ImageSetLabel, {
					AnchorPoint = Vector2.new(0, 0.5),
					Position = UDim2.new(0, text * 16 / 2, 0.5, 0),
					Size = UDim2.fromOffset(16, 16),
					BackgroundTransparency = 0,
					Image = rbxthumb,
					BackgroundColor3 = Color3.fromRGB(209, 209, 209),
					ZIndex = 4 - text,
				}, { fn(style) })
			end
		end

		children.online_indicator = React.createElement("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 0, 0.5, 0),
			Size = UDim2.fromOffset(14, 14),
			BackgroundTransparency = 0,
			BackgroundColor3 = Color3.fromRGB(0, 180, 109),
			ZIndex = 4,
		}, {
			fn(style),
			InExperienceCounter = React.createElement(StyledTextLabel, {
				colorStyle = style.Theme.TextEmphasis,
				fontStyle = style.Font.Footer,
				textXAlignment = Enum.TextXAlignment.Center,
				size = UDim2.fromScale(1, 1),
				lineHeight = 1,
				text = tostring(text),
				textTruncate = Enum.TextTruncate.None,
				richText = false,
			}),
		})

		return React.createElement("Frame", {
			Size = UDim2.fromScale(1, 1),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			BackgroundTransparency = 1,
		}, children), text
	end

	return nil, nil
end

local function CoPlayFooter(p)
	local style = useStyle()
	local font = style.Font
	local activeFriends, text = fn2(p.friends, style)
	local localization = useLocalization({ friendsText = "CommonUI.Features.Label.Friends" })

	return React.createElement("Frame", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
	}, {
		UIListLayout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 6),
		}),
		PresenceList = React.createElement("Frame", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(
				0,
				math.min(3, text or 0) * 16 / 2 + 16,
				0,
				22
			),
			LayoutOrder = 1,
		}, { ActiveFriends = activeFriends }),
		FriendsLabel = React.createElement(StyledTextLabel, {
			colorStyle = style.Theme.TextMuted,
			fontStyle = font.CaptionHeader,
			textXAlignment = Enum.TextXAlignment.Left,
			size = UDim2.new(1, -40, 0, font.BaseSize * font.CaptionHeader.RelativeSize),
			lineHeight = 1,
			text = localization.friendsText,
			textTruncate = Enum.TextTruncate.AtEnd,
			richText = false,
			layoutOrder = 2,
		}),
	})
end

return CoPlayFooter
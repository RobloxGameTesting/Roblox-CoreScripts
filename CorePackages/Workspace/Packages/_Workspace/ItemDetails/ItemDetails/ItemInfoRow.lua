local ItemDetails = script:FindFirstAncestor("ItemDetails")
local parent = ItemDetails.Parent

local React = require(parent.React)
local RoactGamepad = require(parent.RoactGamepad)
local Focusable = RoactGamepad.Focusable
local VerifiedBadges = require(parent.VerifiedBadges)

local UIBlox = require(parent.UIBlox)
local Foundation = require(parent.Foundation)
local Skeleton = Foundation.Skeleton
local normalizeFontFace = Foundation.Utility.normalizeFontFace

local useStyle = UIBlox.Core.Style.useStyle
local useSelectionCursor = UIBlox.App.SelectionImage.useSelectionCursor
local CursorKind = UIBlox.App.SelectionImage.CursorKind
local Images = UIBlox.App.ImageSet.Images
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel

local iconsnavigationpushRight_small = Images["icons/navigation/pushRight_small"]
	or "LuaApp/icons/GameDetails/navigation/pushRight_small"

local vector2 = Vector2.new(14, 14)

local udim = UDim2.new(0.3, 0, 0.8, 0)

local forwardRef = React.forwardRef(function(props, ref)
	local layoutOrder = props.LayoutOrder
	local infoName = props.infoName
	local infoData = props.infoData
	local onActivate = props.onActivate
	local hasVerifiedBadge = props.hasVerifiedBadge
	local isLoading = props.isLoading

	local style = useStyle()
	local theme = style.Theme
	local font = style.Font

	local selectionCursor = useSelectionCursor(CursorKind.RoundedRect)

	local color = theme.TextEmphasis.Color
	local product = font.BaseSize * font.Body.RelativeSize
	local x = -11 - vector2.X
	local flag = ref ~= nil
	local imageButton = if flag then Focusable.ImageButton else "ImageButton"

	local v = not isLoading and hasVerifiedBadge
	return React.createElement(imageButton, {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = layoutOrder,
		Size = UDim2.new(1, 0, 0, if props.hideDivider then 52 else 53),

		[React.Event.Activated] = onActivate,
		NextSelectionUp = props.NextSelectionUp,
		NextSelectionDown = props.NextSelectionDown,
		NextSelectionLeft = props.NextSelectionLeft,
		NextSelectionRight = props.NextSelectionRight,
		ref = ref,
		SelectionImageObject = flag and selectionCursor or nil,
		Selectable = props.Selectable,
	}, {
		Container = React.createElement("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 1, if props.hideDivider then 0 else -1),
		}, {
			InfoNameTextLabel = React.createElement("TextLabel", {
				BackgroundTransparency = 1,
				FontFace = normalizeFontFace(style.Tokens.Typography.BodyLarge.Font),
				Size = UDim2.new(0.5, 0, 1, 0),
				Text = infoName,
				TextColor3 = theme.TextDefault.Color,
				TextSize = product,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Center,
			}),

			InfoDataWithEmoji = v and React.createElement(VerifiedBadges.EmojiWrapper, {
				emoji = VerifiedBadges.emoji.verified,
				font = if onActivate then font.Header2.Font else font.Body.Font,
				anchorPoint = Vector2.new(1, 0),
				position = UDim2.new(1, if onActivate then x else 0, 0, 0),
				size = UDim2.new(0.5, 0, 1, 0),
				automaticSize = Enum.AutomaticSize.None,
				horizontalAlignment = Enum.HorizontalAlignment.Right,
				verticalAlignment = Enum.VerticalAlignment.Center,
			}, {
				InfoDataTextLabel = React.createElement("TextLabel", {
					BackgroundTransparency = 1,
					FontFace = normalizeFontFace(
						if onActivate then style.Tokens.Typography.TitleLarge.Font else style.Tokens.Typography.BodyLarge.Font
					),
					Size = UDim2.new(0, 0, 1, 0),
					Text = infoData,
					TextColor3 = if onActivate then theme.TextEmphasis.Color else theme.TextDefault.Color,
					TextSize = product,
					TextTruncate = Enum.TextTruncate.AtEnd,
					TextScaled = props.TextScaled,
					AutomaticSize = Enum.AutomaticSize.X,
					TextXAlignment = Enum.TextXAlignment.Left,
				}),
			}),

			InfoDataTextLabel = not isLoading and not hasVerifiedBadge and React.createElement("TextLabel", {
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, if onActivate then x else 0, 0, 0),
				BackgroundTransparency = 1,
				FontFace = normalizeFontFace(
					if onActivate then style.Tokens.Typography.TitleLarge.Font else style.Tokens.Typography.BodyLarge.Font
				),
				Size = UDim2.new(0.5, 0, 1, 0),
				Text = infoData,
				TextColor3 = if onActivate then theme.TextEmphasis.Color else theme.TextDefault.Color,
				TextSize = product,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextScaled = props.TextScaled,
				TextXAlignment = Enum.TextXAlignment.Right,
				TextYAlignment = Enum.TextYAlignment.Center,
			}, {
				TextSizeConstraint = props.TextScaled
					and React.createElement("UITextSizeConstraint", { MaxTextSize = product }),
			}),

			LoadingShimmer = isLoading and React.createElement(Skeleton, {
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, 0, 0.5, 0),
				Size = udim,
			}),

			LinkIcon = onActivate and React.createElement(ImageSetLabel, {
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, 0, 0.5, 0),
				Size = UDim2.fromOffset(vector2.X, vector2.Y),
				Image = iconsnavigationpushRight_small,
				ImageColor3 = color,
				BorderSizePixel = 0,
				BackgroundTransparency = 1,
			}),
		}),

		Divider = not props.hideDivider and React.createElement("Frame", {
			BackgroundColor3 = theme.Divider.Color,
			BackgroundTransparency = theme.Divider.Transparency,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 0, 1),
			Position = UDim2.new(0, 0, 1, -1),
		}),
	})
end)

return forwardRef
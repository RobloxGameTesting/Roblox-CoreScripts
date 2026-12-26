local AvatarExperienceSearch = script:FindFirstAncestor("AvatarExperienceSearch")
local parent = AvatarExperienceSearch.Parent

local React = require(parent.React)
local UIBlox = require(parent.UIBlox)

local useDesignTokens = require(parent.Style).useDesignTokens

local FlexLayout = require(AvatarExperienceSearch.Components.FlexLayout)

local SuggestedItemTypeEnum = require(AvatarExperienceSearch.Enums.SuggestedItemTypeEnum)

local StyledTextLabel = UIBlox.App.Text.StyledTextLabel
local Images = UIBlox.App.ImageSet.Images
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local ImageSetButton = UIBlox.Core.ImageSet.ImageSetButton
local useSelectionCursor = UIBlox.App.SelectionImage.useSelectionCursor
local CursorKind = UIBlox.App.SelectionImage.CursorKind

local function mapTokens(data)
	return {
		barBackgroundColor = data.Color.Surface.Surface_0.Color3,
		barBackgroundTransparency = data.Color.Surface.Surface_0.Transparency,
		barHeight = data.Size.Size_1400,
		iconAndTextInputMargin = data.Size.Size_400,
		iconOffsetX = data.Size.Size_100,
		iconContainerSize = data.Size.Size_800,
		textColorGroup = data.Color.Content.Emphasis,
		textFontGroup = data.Typography.BodyLarge,
		textIconColor = data.Color.Content.Emphasis.Color3,
		textIconTransparency = data.Color.Content.Emphasis.Transparency,
		textSize = data.Typography.BodyLarge.FontSize,
		trailingIconSize = data.Size.Size_400,
		autocompleteIconSize = data.Size.Size_600,
		recentIconSize = data.Size.Size_800,
	}
end

local function getIconMap(designTokens)
	return {
		recent = {
			icon = Images["icons/menu/recent"],
			size = designTokens.recentIconSize,
		},
		autocomplete = {
			icon = Images["icons/common/search"],
			size = designTokens.autocompleteIconSize,
		},
	}
end

local function getDisplayProps(kind, designTokens) -- 1 equivalent call inferred from this helper
	local iconMap = getIconMap(designTokens)
	local icon
	local size
	local flag = false
	if kind == SuggestedItemTypeEnum.Recent then
		icon = iconMap.recent.icon
		size = iconMap.recent.size
		flag = true
	elseif kind == SuggestedItemTypeEnum.Autocomplete then
		icon = iconMap.autocomplete.icon
		size = iconMap.autocomplete.size
	end
	return icon, size, flag
end

local function SuggestedItem(props, ref)
	local designTokens = useDesignTokens(mapTokens)

	local height = props.height or designTokens.barHeight
	local text = props.text
	local displayProps, size, v = getDisplayProps(props.type, designTokens) -- inferred equivalent call

	local selectionImageObject = useSelectionCursor(CursorKind.RoundedRect)
	local selectionImageObject2 = useSelectionCursor(CursorKind.RoundedRectNoInset)

	local fontSize = designTokens.textFontGroup.FontSize

	local function onActivate()
		props.onActivate()
	end

	local function onTrailingButtonActivate()
		if props.onTrailingButtonActivate then
			props.onTrailingButtonActivate()
		end
	end

	return React.createElement(FlexLayout, {
		Size = UDim2.new(1, 0, 0, height),
		AnchorPoint = Vector2.new(0, 0),
		Position = UDim2.new(0, 0, 0, 0),
		BackgroundColor3 = designTokens.barBackgroundColor,
		BackgroundTransparency = designTokens.barBackgroundTransparency,
		LayoutOrder = props.layoutOrder,
		BorderSizePixel = 0,

		margin = designTokens.iconOffsetX,
		flexSlot = React.createElement("ImageButton", {
			Size = UDim2.new(1, 0, 0, 0),
			BackgroundTransparency = 1,
			AutomaticSize = Enum.AutomaticSize.Y,
			BorderSizePixel = 0,
			AutoButtonColor = false,
			[React.Event.Activated] = onActivate,
			[React.Tag] = "data-testid=AvatarExperienceSearch_SuggestedItem_ImageButton",
			SelectionImageObject = selectionImageObject2,
			ref = ref,
		}, {
			ButtonChildren = React.createElement(FlexLayout, {
				margin = designTokens.iconOffsetX,
				reverse = true,
				rigidSlot = React.createElement("Frame", {
					AnchorPoint = Vector2.new(0, 0.5),
					Size = UDim2.fromOffset(designTokens.iconContainerSize, designTokens.iconContainerSize),
					BackgroundTransparency = 1,
					Position = UDim2.new(0, 0, 0.5, 0),
				}, {
					SuggestedItemLeadingIcon = React.createElement(ImageSetLabel, {
						AnchorPoint = Vector2.new(0.5, 0.5),
						Image = displayProps,
						ImageColor3 = designTokens.textIconColor,
						ImageTransparency = designTokens.textIconTransparency,
						BackgroundTransparency = 1,
						Position = UDim2.new(0.5, 0, 0.5, 0),
						Size = UDim2.fromOffset(size, size),
					}),
				}),
				flexSlot = React.createElement("Frame", {
					BackgroundTransparency = 1,
					Size = UDim2.new(1, 0, 0, height),
				}, {
					UIListLayout = React.createElement("UIListLayout", {
						VerticalAlignment = Enum.VerticalAlignment.Center,
					}),
					TextLabel = React.createElement(StyledTextLabel, {
						fontStyle = designTokens.textFontGroup,
						colorStyle = designTokens.textColorGroup,
						text = text or "",
						textWrapped = false,
						textTruncate = Enum.TextTruncate.AtEnd,
						textXAlignment = Enum.TextXAlignment.Left,
						textYAlignment = Enum.TextYAlignment.Top,
						automaticSize = Enum.AutomaticSize.X,
						size = UDim2.new(1, 0, 0, fontSize),
					}),
				}),
			}),
		}),
		rigidSlot = if v
			then React.createElement(ImageSetButton, {
				AnchorPoint = Vector2.new(0, 0.5),
				Image = Images["icons/navigation/close_small"],
				ImageColor3 = designTokens.textIconColor,
				ImageTransparency = designTokens.textIconTransparency,
				BackgroundTransparency = 1,
				Position = UDim2.new(0, 0, 0.5, 0),
				Size = UDim2.fromOffset(designTokens.trailingIconSize, designTokens.trailingIconSize),
				[React.Event.Activated] = onTrailingButtonActivate,
				[React.Tag] = "data-testid=AvatarExperienceSearch_SuggestedItem_TrailingButton",
				SelectionImageObject = selectionImageObject,
			})
			else nil,
	})
end

return React.forwardRef(SuggestedItem)
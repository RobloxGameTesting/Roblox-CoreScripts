local CollectionViews = script:FindFirstAncestor("CollectionViews")
local parent = CollectionViews.Parent

local React = require(parent.React)
local Cryo = require(parent.Cryo)
local UIBlox = require(parent.UIBlox)
local Images = UIBlox.App.ImageSet.Images
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local TooltipOrientation = UIBlox.App.Dialog.Enum.TooltipOrientation
local Style = require(parent.Style)
local useDesignTokens = Style.useDesignTokens
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local normalizeFontFace = require(parent.Foundation).Utility.normalizeFontFace
local IconWithTooltip = require(parent.AppBlox).IconWithTooltip
local Responsive = require(parent.Responsive)
local usePreferredInput = Responsive.usePreferredInput
local checkAndFormatPossibleLink = require(CollectionViews.checkAndFormatPossibleLink)
local SeeAllButtonType_Legacy = require(CollectionViews.SeeAllButtonType_Legacy)
local CollectionHeaderMenu = require(CollectionViews.CollectionHeaderMenu)

local SharedFlags = require(parent.SharedFlags)
local FFlagLuaAppSortHeaderAnchorTag = SharedFlags.FFlagLuaAppSortHeaderAnchorTag
local FFlagSduiComponentsUseFoundationTokens = SharedFlags.FFlagSduiComponentsUseFoundationTokens

local FFlagLuaAppLegacyHomePersonalizedRecommendationsEntryPoint = SharedFlags.FFlagLuaAppLegacyHomePersonalizedRecommendationsEntryPoint

local iconsactionstruncationCollapse_small = Images["icons/actions/truncationCollapse_small"]
local iconsactionscycleRight = Images["icons/actions/cycleRight"]

local v = {
	AutomaticSize = Enum.AutomaticSize.Y,
	Size = UDim2.new(1, 0, 0, 0),
	tooltipSupportsVR = true,
	tooltipSupportsTenFootUi = true,
}

local function HeaderButton(props)
	local tokens = if FFlagSduiComponentsUseFoundationTokens then useTokens() else useDesignTokens()
	local size_400 = tokens.Size.Size_400
	local emphasis = tokens.Color.Content.Emphasis
	local image = props.image
	return React.createElement(ImageSetLabel, {
		Size = props.Size or UDim2.new(0, size_400, 0, size_400),
		BackgroundTransparency = 1,
		Image = image,
		ImageColor3 = emphasis.Color3,
		ImageTransparency = emphasis.Transparency,
		LayoutOrder = props.LayoutOrder,
		Rotation = props.Rotation,
		AnchorPoint = props.AnchorPoint,
		Position = props.Position,
	})
end

local function CollectionHeader(p)
	local joined = Cryo.Dictionary.join(v, p)

	local state, setState = React.useBinding(0)
	local callback = React.useCallback(function(guiObject)
		setState(guiObject.AbsoluteSize.X)
	end, {})

	local preferredInput = usePreferredInput()

	local tokens = if FFlagSduiComponentsUseFoundationTokens then useTokens() else useDesignTokens()
	local titleTypography = joined.titleTypography or tokens.Typography.HeadingSmall
	local titleColor = joined.titleColor or tokens.Color.Content.Emphasis

	local subtitleTypography = joined.subtitleTypography or tokens.Typography.BodySmall

	local fontSize = joined.subtitleTypography and joined.subtitleTypography.FontSize or 17.64 * tokens.Stroke.Standard
	local subtitleColor = joined.subtitleColor or tokens.Color.Content.Default

	local size_50 = tokens.Size.Size_50

	local size_300 = tokens.Size.Size_300

	local flag = not joined.hideButton and preferredInput ~= Responsive.Input.Directional

	local v2 = if flag and joined.onActivate then true else false

	local size_700 = tokens.Size.Size_700

	local size_100 = tokens.Size.Size_100

	local size_500 = tokens.Size.Size_500

	local hasTooltipInfoText = joined.tooltipInfoText ~= nil
	local size_500_2 = if v2 then size_500 else 0
	local v3 = if hasTooltipInfoText then size_700 + size_300 else 0
	local v4 = if hasTooltipInfoText then v3 else 0
	local flag2 = joined.subtitle ~= nil and joined.subtitle ~= ""
	local richText, text = checkAndFormatPossibleLink(joined.subtitle)

	local v5 = if joined.onActivateSubtitle then joined.onActivateSubtitle else joined.onActivate
	if joined.onActivateSubtitle then
		richText = true
	end
	local v6 = richText and not joined.hideSubtitleChevron and not v2
	local size_250 = tokens.Size.Size_250
	local size_250_2 = if v6 then size_250 else 0
	local v7 = richText and v5 ~= nil

	local menuItems
	local size_1000
	local v8
	if FFlagLuaAppLegacyHomePersonalizedRecommendationsEntryPoint then
		menuItems = if joined.menuItems and #joined.menuItems > 0 then joined.menuItems else nil

		size_1000 = tokens.Size.Size_1000
		v8 = if menuItems then size_1000 + size_300 else 0
	end

	return React.createElement("Frame", {
		Position = joined.Position,
		AutomaticSize = joined.AutomaticSize,
		Size = joined.Size,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = joined.LayoutOrder,
		ZIndex = joined.ZIndex,
		[React.Tag] = if FFlagLuaAppSortHeaderAnchorTag then joined.headerTag else nil,
		[React.Change.AbsoluteSize] = callback,
	}, {
		LeftContentFrame = React.createElement(v2 and "TextButton" or "Frame", {
			Text = v2 and "" or nil,
			Size = UDim2.new(
				1,
				if FFlagLuaAppLegacyHomePersonalizedRecommendationsEntryPoint then -v4 - v8 else -v4,
				0,
				0
			),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			AnchorPoint = joined.AnchorPoint,
			BorderSizePixel = 0,
			AutoButtonColor = if v2 then false else nil,
			[React.Event.Activated] = if v2 then joined.onActivate else nil,
			Active = v2,
			Selectable = v2,
		}, {
			UIListLayout = React.createElement("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				FillDirection = Enum.FillDirection.Vertical,
				Padding = UDim.new(0, size_50),
				HorizontalAlignment = Enum.HorizontalAlignment.Left,
				VerticalAlignment = Enum.VerticalAlignment.Center,
			}),
			TitleContainer = React.createElement("Frame", {
				AutomaticSize = Enum.AutomaticSize.Y,
				Size = UDim2.new(1, 0, 0, 0),
				LayoutOrder = 1,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
			}, {
				UIListLayout = React.createElement("UIListLayout", {
					SortOrder = Enum.SortOrder.LayoutOrder,
					FillDirection = Enum.FillDirection.Horizontal,
					Padding = UDim.new(0, size_100),
					HorizontalAlignment = Enum.HorizontalAlignment.Left,
					VerticalAlignment = Enum.VerticalAlignment.Center,
				}),
				Title = if typeof(joined.title) == "string"
					then React.createElement("TextLabel", {
						BackgroundTransparency = 1,
						Text = joined.title,
						AutomaticSize = Enum.AutomaticSize.XY,
						Size = UDim2.new(0, 0, 0, 0),
						FontFace = normalizeFontFace(titleTypography.Font),
						TextSize = titleTypography.FontSize,
						TextTransparency = titleColor.Transparency,
						TextColor3 = titleColor.Color3,
						TextWrapped = false,
						TextTruncate = Enum.TextTruncate.SplitWord,
						TextXAlignment = Enum.TextXAlignment.Left,
						LayoutOrder = 1,
					}, {
						UISizeConstraint = React.createElement("UISizeConstraint", {
							MaxSize = state:map(function(value: number): Vector2?
								local x
								if FFlagLuaAppLegacyHomePersonalizedRecommendationsEntryPoint then
									x = value - size_500_2 - v3 - v8
								else
									x = value - size_500_2 - v3
								end
								if x > 0 then
									return Vector2.new(x, math.huge)
								end
								return nil
							end),
						}),
					})
					elseif typeof(joined.title) == "function" then joined.title()
					else nil,

				SeeAllButton = v2 and React.createElement(HeaderButton, {
					LayoutOrder = 2,
					Size = UDim2.fromOffset(size_500, size_500),
					image = iconsactionscycleRight,
				}) or nil,
			}),
			SubtitleFrame = flag2 and React.createElement(v7 and "TextButton" or "Frame", {
				LayoutOrder = 2,
				Text = v7 and "" or nil,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				AutoButtonColor = if v7 then false else nil,
				[React.Event.Activated] = if v7 then v5 else nil,
				Active = v7,
				Selectable = v7,
			}, {
				UIListLayout = React.createElement("UIListLayout", {
					SortOrder = Enum.SortOrder.LayoutOrder,
					FillDirection = Enum.FillDirection.Horizontal,
					Padding = UDim.new(0, tokens.Size.Size_50),
					HorizontalAlignment = Enum.HorizontalAlignment.Left,
					VerticalAlignment = Enum.VerticalAlignment.Center,
				}),
				Subtitle = React.createElement("TextLabel", {
					LayoutOrder = 1,
					BackgroundTransparency = 1,
					Text = text,
					AutomaticSize = Enum.AutomaticSize.XY,
					Size = UDim2.new(0, 0, 0, 0),
					FontFace = normalizeFontFace(subtitleTypography.Font),
					TextSize = fontSize,
					TextTransparency = titleColor.Transparency,
					TextColor3 = subtitleColor.Color3,
					TextWrapped = false,
					TextTruncate = Enum.TextTruncate.SplitWord,
					TextXAlignment = Enum.TextXAlignment.Left,
					RichText = richText,
				}, {
					UISizeConstraint = React.createElement("UISizeConstraint", {
						MaxSize = state:map(function(value: number): Vector2?
							local x
							if FFlagLuaAppLegacyHomePersonalizedRecommendationsEntryPoint then
								x = value - size_250_2 - v8
							else
								x = value - size_250_2
							end
							if x > 0 then
								return Vector2.new(x, math.huge)
							end
							return nil
						end),
					}),
				}),

				SubtitleLinkArrow = v6 and React.createElement("Frame", {
					LayoutOrder = 2,
					Size = UDim2.fromOffset(size_250_2, size_250_2),
					BackgroundTransparency = 1,
					ClipsDescendants = true,
				}, {
					Icon = React.createElement(HeaderButton, {
						image = iconsactionstruncationCollapse_small,
						Size = UDim2.new(1, tokens.Size.Size_50, 1, tokens.Size.Size_50),
						Rotation = 90,
						Position = UDim2.fromScale(0.5, 0.5),
						AnchorPoint = Vector2.new(0.5, 0.5),
					}),
				}) or nil,
			}) or nil,
		}),

		IconWithTooltip = hasTooltipInfoText and React.createElement(IconWithTooltip, {
			tooltipOrientation = TooltipOrientation.Bottom,
			hoverText = joined.tooltipInfoText,
			triggerPointName = "IconWithTooltip",
			onActivateTooltip = joined.onActivateInfoIcon,
			supportVR = joined.tooltipSupportsVR,
			supportTenFootUi = joined.tooltipSupportsTenFootUi,
			size = UDim2.new(0, size_700, 0, size_700),
			position = if flag2
				then UDim2.new(
					1,
					if FFlagLuaAppLegacyHomePersonalizedRecommendationsEntryPoint then -v8 else 0,
					0,
					0
				)
				else UDim2.new(
					1,
					if FFlagLuaAppLegacyHomePersonalizedRecommendationsEntryPoint then -v8 else 0,
					0.5,
					0
				),
			anchorPoint = if flag2 then Vector2.new(1, 0) else Vector2.new(1, 0.5),
		}) or nil,
		HeaderMenu = if FFlagLuaAppLegacyHomePersonalizedRecommendationsEntryPoint and menuItems
			then React.createElement("Frame", {
				Size = UDim2.fromOffset(size_1000, 0),
				BackgroundTransparency = 1,
				Position = if flag2 then UDim2.fromScale(1, 0) else UDim2.fromScale(1, 0.5),
				AnchorPoint = if flag2 then Vector2.new(1, 0) else Vector2.new(1, 0.5),
			}, {
				Menu = React.createElement(CollectionHeaderMenu, {
					menuItems = menuItems,
					anchorPoint = if flag2 then Vector2.zero else Vector2.new(0, 0.5),
				}),
			})
			else nil,
	})
end

return React.memo(CollectionHeader)
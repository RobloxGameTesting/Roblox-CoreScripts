local AvatarExperienceUIKit = script:FindFirstAncestor("AvatarExperienceUIKit")
local parent = AvatarExperienceUIKit.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace
local useLocalization = require(parent.Localization).Hooks.useLocalization
local UIBlox = require(parent.UIBlox)
local IconWithTooltip = require(parent.AppBlox).IconWithTooltip
local TooltipOrientation = UIBlox.App.Dialog.Enum.TooltipOrientation

local Button = UIBlox.App.Button.Button
local ButtonType = UIBlox.App.Button.Enum.ButtonType
local StandardButtonSize = UIBlox.App.Button.Enum.StandardButtonSize
local useDesignTokens = require(parent.Style).useDesignTokens

local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FFlagAXWidgetHeaderTreatEmptyTextAsNil = AvatarExperienceFlags.FFlagAXWidgetHeaderTreatEmptyTextAsNil
local FFlagAXCatalogItemInformationPopover = AvatarExperienceFlags.FFlagAXCatalogItemInformationPopover
local FFlagAXWidgetHeaderFlexLayout = AvatarExperienceFlags.FFlagAXWidgetHeaderFlexLayout

local function nonEmptyOrNil(kind: string?): string? -- 4 equivalent calls inferred from this helper
	return if kind ~= nil and kind ~= "" then kind else nil
end

local function WidgetHeader(props)
	local state, setState = React.useBinding(Vector2.new())
	local designTokens = useDesignTokens()
	local localization = useLocalization({
		title = props.titleKey,
		description = props.descriptionKey,
		seeAllButtonText = "Feature.Catalog.ActionSeeAll",
	})
	local text, text2

	if FFlagAXWidgetHeaderTreatEmptyTextAsNil then
		text = nonEmptyOrNil(props.titleText) or nonEmptyOrNil(localization.title) -- inferred equivalent call
		text2 = nonEmptyOrNil(props.descriptionText) or nonEmptyOrNil(localization.description) -- inferred equivalent call
	else
		text = if props.titleText then props.titleText else localization.title
		text2 = if props.descriptionText then props.descriptionText else localization.description
	end

	local v = FFlagAXCatalogItemInformationPopover
		and props.informationPopoverText ~= nil
		and props.informationPopoverText ~= ""
		and props.onInformationIconActivated ~= nil

	local title = if text
		then React.createElement("TextLabel", {
			LayoutOrder = 1,
			Text = text,
			FontFace = normalizeFontFace(designTokens.Typography.HeadingSmall.Font),
			TextSize = designTokens.Typography.HeadingSmall.FontSize,
			LineHeight = designTokens.Typography.HeadingSmall.LineHeight,
			TextColor3 = designTokens.Color.Content.Emphasis.Color3,
			TextTransparency = designTokens.Color.Content.Emphasis.Transparency,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Size = if v then UDim2.fromOffset(0, 0) else UDim2.fromScale(1, 0),
			AutomaticSize = if v then Enum.AutomaticSize.XY else Enum.AutomaticSize.Y,
			TextXAlignment = Enum.TextXAlignment.Left,
			BackgroundTransparency = 1,
		}, {
			UIFlexItem = if v then React.createElement("UIFlexItem", {
				FlexMode = Enum.UIFlexMode.Shrink,
			}) else nil,

			UISizeConstraint = if FFlagAXWidgetHeaderFlexLayout then nil
				elseif props.seeAllCallback then React.createElement("UISizeConstraint", {
					MinSize = state:map(function(vector2: Vector2)
						return Vector2.new(0, vector2.Y)
					end),
				})
				else nil,
		})
		else nil

	local title2
	if text then
		title2 = if v
			then React.createElement("Frame", {
				LayoutOrder = 1,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
			}, {
				UIListLayout = React.createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Horizontal,
					HorizontalFlex = Enum.UIFlexAlignment.Fill,
					SortOrder = Enum.SortOrder.LayoutOrder,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					Padding = UDim.new(0, designTokens.Size.Size_100),
				}),
				Title = title,
				InformationIcon = React.createElement("Frame", {
					LayoutOrder = 2,
					Size = UDim2.fromOffset(0, 0),
					AutomaticSize = Enum.AutomaticSize.XY,
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
				}, {
					UIFlexItem = React.createElement("UIFlexItem", {
						FlexMode = Enum.UIFlexMode.None,
					}),
					Icon = React.createElement(IconWithTooltip, {
						tooltipOrientation = TooltipOrientation.Right,

						hoverText = props.informationPopoverText,
						onActivateTooltip = props.onInformationIconActivated,
						triggerPointName = "CatalogItemInformationTooltip",
						supportTenFootUi = true,
						supportVR = true,
					}),
				}),
			})
			else title
	end

	return React.createElement("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = props.LayoutOrder,
	}, {
		UIListLayout = if FFlagAXWidgetHeaderFlexLayout
			then React.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Right,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, designTokens.Size.Size_300),
			})
			else nil,

		TitleDescriptionFrame = if text or text2
			then React.createElement("Frame", {
				LayoutOrder = if FFlagAXWidgetHeaderFlexLayout then 1 else nil,
				Size = if FFlagAXWidgetHeaderFlexLayout then UDim2.new(1, 0, 0, 0)
					elseif props.seeAllCallback then state:map(function(vector2: Vector2)
						return UDim2.new(1, 0 - (vector2.X + designTokens.Size.Size_300), 0, 0)
					end)
					else UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
			}, {
				UIFlexItem = if FFlagAXWidgetHeaderFlexLayout
					then React.createElement("UIFlexItem", { FlexMode = Enum.UIFlexMode.Shrink })
					else nil,

				UIListLayout = React.createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Vertical,
					SortOrder = Enum.SortOrder.LayoutOrder,
					Padding = UDim.new(0, designTokens.Size.Size_100),
				}),
				Title = title2,
				Description = if text2
					then React.createElement("TextLabel", {
						LayoutOrder = 2,
						Text = text2,
						FontFace = normalizeFontFace(designTokens.Typography.BodyLarge.Font),
						TextSize = designTokens.Typography.BodyLarge.FontSize,
						TextColor3 = designTokens.Color.Content.Default.Color3,
						TextTransparency = designTokens.Color.Content.Default.Transparency,
						TextTruncate = Enum.TextTruncate.SplitWord,
						Size = UDim2.fromScale(1, 0),
						AutomaticSize = Enum.AutomaticSize.Y,
						TextXAlignment = Enum.TextXAlignment.Left,
						BackgroundTransparency = 1,
					})
					else nil,
			})
			else nil,

		SeeAll = if FFlagAXWidgetHeaderFlexLayout and props.seeAllCallback
			then React.createElement(Button, {
				buttonType = ButtonType.Secondary,
				layoutOrder = 2,
				text = localization.seeAllButtonText,
				fitContent = true,
				standardSize = StandardButtonSize.XSmall,
				onActivated = props.seeAllCallback,
				buttonRef = props.seeAllRef,
				NextSelectionDown = props.NextSelectionDown,
				NextSelectionUp = props.NextSelectionUp,
			})
			elseif props.seeAllCallback then React.createElement(Button, {
				buttonType = ButtonType.Secondary,
				anchorPoint = Vector2.new(1, 0),
				position = UDim2.fromScale(1, 0),
				text = localization.seeAllButtonText,
				fitContent = true,
				standardSize = StandardButtonSize.XSmall,
				onActivated = props.seeAllCallback,
				buttonRef = props.seeAllRef,
				[React.Change.AbsoluteSize] = function(guiObject)
					setState(guiObject.AbsoluteSize)
				end,
				NextSelectionDown = props.NextSelectionDown,
				NextSelectionUp = props.NextSelectionUp,
			})
			else nil,
	})
end

return WidgetHeader
local GameFilters = script:FindFirstAncestor("GameFilters")

local parent = GameFilters.Parent
local DiscoveryTypes = require(parent.DiscoveryTypes)
local Foundation = require(parent.Foundation)
local RadioGroup = Foundation.RadioGroup
local View = Foundation.View
local Badge = Foundation.Badge
local Text = Foundation.Text
local React = require(parent.React)

local FFlagLuaAppChartsFilterOptionTextTag = require(parent.SharedFlags).FFlagLuaAppChartsFilterOptionTextTag

local useTokens = Foundation.Hooks.useTokens

local function FilterMenuOptions(props)
	local tokens = useTokens()

	local xxLarge = tokens.Padding.XXLarge

	local elements = {
		Padding = React.createElement("UIPadding", {
			PaddingTop = UDim.new(0, tokens.Padding.Medium),
			PaddingBottom = UDim.new(0, tokens.Padding.Medium),
		}),
		SizeConstraint = if FFlagLuaAppChartsFilterOptionTextTag
			then nil
			else React.createElement("UISizeConstraint", {
				MaxSize = props.containerMaxWidthBinding:map(
					function(value: number)
						return Vector2.new(value - 3 * xxLarge, math.huge)
					end
				),
			}),
		Layout = if FFlagLuaAppChartsFilterOptionTextTag
			then React.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				HorizontalFlex = Enum.UIFlexAlignment.Fill,
			})
			else nil,
	}

	for layoutOrder, option in props.options do
		local v
		if FFlagLuaAppChartsFilterOptionTextTag then
			v = option.optionContextTag ~= nil and option.optionContextTag ~= ""
		end

		table.insert(elements, if FFlagLuaAppChartsFilterOptionTextTag then React.createElement(RadioGroup.Item, {
			value = option.optionId,
			LayoutOrder = layoutOrder,
			label = React.createElement(
				View,
				{ tag = "size-0 auto-xy row gap-medium flex-between align-y-center fill" },
				{
					OptionItem = React.createElement(Text, {
						tag = {
							["auto-xy content-default gui-object-defaults size-0 text-color-defaults text-defaults text-size-defaults text-title-medium text-truncate-split text-align-x-left text-align-y-center shrink"] = true,
							["text-wrap"] = true,
						},
						LayoutOrder = 1,
						Text = option.optionDisplayName,
						textStyle = if props.selectedOptionId == option.optionId
							then tokens.Color.Content.Emphasis
							else tokens.Color.Content.Default,
					}, {
						SizeConstraint = React.createElement("UISizeConstraint", {
							MaxSize = Vector2.new(tokens.Size.Size_3000 * 3, math.huge),
						}),
					}),

					ContextTag = v and React.createElement(
						View,
						{ tag = "auto-xy size-0", LayoutOrder = 2 },
						{
							Badge = React.createElement(Badge, {
								variant = Foundation.Enums.BadgeVariant.Neutral,
								text = option.optionContextTag,
							}),

							SizeConstraint = React.createElement("UISizeConstraint", {
								MaxSize = Vector2.new(tokens.Size.Size_3000, math.huge),
							}),
						}
					) or nil,
				}
			),
		}) else React.createElement(RadioGroup.Item, {
			value = option.optionId,
			label = option.optionDisplayName,
		}))
	end

	if FFlagLuaAppChartsFilterOptionTextTag then
		return React.createElement("Frame", {
			LayoutOrder = props.LayoutOrder,
			BackgroundTransparency = 1,
			AutomaticSize = Enum.AutomaticSize.X,
			Size = props.Size,
		}, {
			Padding = React.createElement("UIPadding", {
				PaddingLeft = UDim.new(0, xxLarge),
				PaddingRight = UDim.new(0, xxLarge),
			}),
			ScrollingFrame = React.createElement("ScrollingFrame", {
				AutomaticCanvasSize = Enum.AutomaticSize.XY,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				CanvasSize = UDim2.fromScale(0, 0),
				ClipsDescendants = true,
				ElasticBehavior = Enum.ElasticBehavior.Always,
				ScrollBarThickness = 0,
				ScrollingDirection = Enum.ScrollingDirection.Y,
				Selectable = false,
				AutomaticSize = Enum.AutomaticSize.X,
				Size = UDim2.fromScale(1, 1),
				[React.Change.AbsoluteCanvasSize] = props.onCanvasSizeChanged,
			}, {
				RadioGroup = React.createElement(RadioGroup.Root, {
					value = props.selectedOptionId,
					onValueChanged = props.onSelectedOptionChanged,
				}, elements),
				Layout = React.createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Vertical,
					HorizontalFlex = Enum.UIFlexAlignment.Fill,
				}),
			}),
		})
	end

	return React.createElement("ScrollingFrame", {
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.fromScale(1, 0),
		ClipsDescendants = true,
		ElasticBehavior = Enum.ElasticBehavior.Always,
		LayoutOrder = props.LayoutOrder,
		ScrollBarThickness = 0,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		Selectable = false,
		Size = props.Size,
	}, {
		MenuFrame = React.createElement("Frame", {
			BackgroundTransparency = 1,
			AutomaticSize = Enum.AutomaticSize.XY,
			[React.Change.AbsoluteSize] = function(guiObject)
				props.onCanvasSizeChanged(guiObject.AbsoluteSize)
			end,
		}, {
			Padding = React.createElement("UIPadding", {
				PaddingLeft = UDim.new(0, xxLarge),
				PaddingRight = UDim.new(0, xxLarge),
			}),
			RadioGroup = React.createElement(RadioGroup.Root, {
				value = props.selectedOptionId,
				onValueChanged = props.onSelectedOptionChanged,
			}, elements),
		}),
	})
end

return FilterMenuOptions
local SduiSharedContent = script:FindFirstAncestor("SduiSharedContent")
local parent = SduiSharedContent.Parent

local Cryo = require(parent.Cryo)
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local SduiCompat = require(parent.SduiCompat)

local FFlagSduiContentRatingLabelIarcSupport = require(parent.SharedFlags).FFlagSduiContentRatingLabelIarcSupport

local Text = Foundation.Text
local Image = Foundation.Image
local View = Foundation.View
local useTokens = Foundation.Hooks.useTokens
local useScaledValue = Foundation.Hooks.useScaledValue
local text = FFlagSduiContentRatingLabelIarcSupport and ", " or nil
local fn = if FFlagSduiContentRatingLabelIarcSupport
	then function(p, p2, separator: string): string?
		local joined = Cryo.List.join(
			if type(p) == "table" then p else {},
			if type(p2) == "table" then p2 else {}
		)
		local filtered = Cryo.List.filter(joined, function(value)
			return type(value) == "string" and value ~= ""
		end)
		if #filtered > 0 then
			return table.concat(filtered, separator)
		end
		return nil
	end
	else nil

local function SduiContentRatingLabel(props)
	local scaledValue = useScaledValue(props.width or 450)
	local tokens = useTokens()

	if FFlagSduiContentRatingLabelIarcSupport then
		local flag = type(props.title) == "string" and props.title ~= ""
		local v
		if type(props.descriptionSeparator) == "string" and props.descriptionSeparator ~= "" then
			v = props.descriptionSeparator
		else
			v = text
		end

		local text2 = fn(props.descriptors, props.interactiveElements, v)

		return React.createElement(View, {
			tag = "row align-y-center gap-medium size-full-0 auto-y padding-medium stroke-default radius-medium",
			sizeConstraint = {
				MaxSize = Vector2.new(scaledValue, math.huge),
			},
			onActivated = props.onActivated,
			stateLayer = { affordance = Foundation.Enums.StateLayerAffordance.None },
			LayoutOrder = props.layoutOrder,
			testId = props.testId,
		}, {
			RatingIcon = props.iconComponent,
			TextColumn = if flag or text2
				then React.createElement(
					View,
					{ tag = "col fill auto-y", LayoutOrder = 2 },
					{
						RatingTitle = if flag
							then React.createElement(Text, {
								Text = props.title,
								tag = "size-full-0 auto-y text-wrap text-align-x-left content-emphasis",
								fontStyle = props.titleFontStyle or tokens.Typography.TitleSmall,
								LayoutOrder = 1,
							})
							else nil,

						RatingDescription = if text2
							then React.createElement(Text, {
								Text = text2,
								tag = "size-full-0 auto-y text-wrap text-align-x-left content-muted",
								fontStyle = props.fontStyle or tokens.Typography.BodySmall,
								LayoutOrder = 2,
							})
							else nil,
					}
				)
				else nil,
		})
	end

	return React.createElement(View, {
		tag = "padding-medium gap-large radius-medium row align-y-center stroke-default size-full-0 auto-y",
		onActivated = props.onActivated,
		stateLayer = { affordance = Foundation.Enums.StateLayerAffordance.None },
		LayoutOrder = props.layoutOrder,
	}, {
		SizeConstraint = React.createElement("UISizeConstraint", {
			MaxSize = Vector2.new(scaledValue, math.huge),
			MinSize = Vector2.new(0, tokens.Size.Size_1700),
		}),
		RatingImage = if props.image
			then React.createElement(Image, {
				Image = props.image,
				tag = "size-1700-1700",
				ScaleType = Enum.ScaleType.Fit,
				LayoutOrder = 1,
			})
			else nil,

		RatingText = React.createElement(Text, {
			Text = props.displayText or "",
			tag = "fill auto-y text-wrap text-align-x-left",
			LayoutOrder = 2,
			fontStyle = props.fontStyle,
		}),
	})
end

return React.memo(SduiContentRatingLabel)
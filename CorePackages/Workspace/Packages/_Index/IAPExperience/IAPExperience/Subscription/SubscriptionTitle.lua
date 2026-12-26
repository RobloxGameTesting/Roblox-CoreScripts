local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent

local UIBlox = require(parent3.UIBlox)
local Foundation = require(parent3.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace
local React = require(parent3.React)

local withStyle = UIBlox.Style.withStyle
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel

local Roact = require(parent3.Roact)
local t = require(parent3.t)
local SubscriptionTitle = Roact.PureComponent:extend("SubscriptionTitle")

SubscriptionTitle.validateProps = t.strictInterface({
	name = t.string,
	displayPrice = t.string,
	subscriptionProviderName = t.string,
	period = t.string,
	disclaimerText = t.string,
	layoutOrder = t.number,
	contentHeight = t.number,
	itemIcon = t.any,
})

local function createSubscriptionInfo(props, flag) -- 2 equivalent calls inferred from this helper
	return withStyle(function(p)
		local theme = p.Theme

		return React.createElement("Frame", {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			LayoutOrder = props.layoutOrder,
		}, {
			Layout = React.createElement("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				HorizontalAlignment = flag and Enum.HorizontalAlignment.Left or Enum.HorizontalAlignment.Center,
				Padding = UDim.new(0, 8),
			}),
		}, {
			AppName = React.createElement("TextLabel", {
				Size = UDim2.new(1, 0, 0, 20),
				BackgroundTransparency = 1,
				Text = props.subscriptionProviderName,
				TextSize = 16,
				TextColor3 = theme.TextEmphasis.Color,
				TextTransparency = theme.TextEmphasis.Transparency,
				FontFace = normalizeFontFace(p.Tokens.Typography.BodyLarge.Font),
				TextXAlignment = flag and Enum.TextXAlignment.Left or Enum.TextXAlignment.Center,
				TextWrapped = true,
				LayoutOrder = props.layoutOrder,
			}),
		}, {
			Title = React.createElement("TextLabel", {
				Size = UDim2.new(1, 0, 0, 20),
				BackgroundTransparency = 1,
				Text = props.name,
				TextSize = 20,
				TextColor3 = theme.TextEmphasis.Color,
				TextTransparency = theme.TextEmphasis.Transparency,
				FontFace = normalizeFontFace(p.Tokens.Typography.BodyLarge.Font),
				TextXAlignment = flag and Enum.TextXAlignment.Left or Enum.TextXAlignment.Center,
				TextWrapped = true,
				LayoutOrder = props.layoutOrder + 1,
			}),
		}, {
			PriceFrame = React.createElement("Frame", {
				BorderSizePixel = 0,
				BackgroundColor3 = Color3.fromRGB(255, 0, 0),
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				LayoutOrder = props.layoutOrder + 2,
			}, {
				Layout = React.createElement("UIListLayout", {
					SortOrder = Enum.SortOrder.LayoutOrder,
					HorizontalAlignment = flag and Enum.HorizontalAlignment.Left or Enum.HorizontalAlignment.Center,
					FillDirection = Enum.FillDirection.Horizontal,
				}),
				Price = React.createElement("TextLabel", {
					Size = UDim2.new(0, 0, 0, 16),
					BackgroundTransparency = 1,
					Text = props.displayPrice,
					TextSize = 16,
					TextColor3 = theme.TextEmphasis.Color,
					TextTransparency = theme.TextDefault.Transparency,
					FontFace = normalizeFontFace(p.Tokens.Typography.BodyLarge.Font),
					RichText = true,
					TextXAlignment = flag and Enum.TextXAlignment.Left or Enum.TextXAlignment.Center,
					TextWrapped = true,
					LayoutOrder = props.layoutOrder + 1,
					AutomaticSize = Enum.AutomaticSize.X,
				}),
				Period = React.createElement("TextLabel", {
					Size = UDim2.new(0, 0, 0, 16),
					BackgroundTransparency = 1,
					Text = props.period,
					TextSize = 16,
					TextColor3 = theme.TextDefault.Color,
					TextTransparency = theme.TextDefault.Transparency,
					FontFace = normalizeFontFace(p.Tokens.Typography.BodyLarge.Font),
					RichText = true,
					TextXAlignment = flag and Enum.TextXAlignment.Left or Enum.TextXAlignment.Center,
					TextWrapped = true,
					LayoutOrder = props.layoutOrder + 1,
					AutomaticSize = Enum.AutomaticSize.X,
				}),
			}),
		}, {
			DisclaimerText = React.createElement("TextLabel", {
				Size = UDim2.new(1, 0, 0, 16),
				BackgroundTransparency = 1,
				Text = props.disclaimerText,
				TextSize = 16,
				TextColor3 = theme.TextDefault.Color,
				FontFace = normalizeFontFace(p.Tokens.Typography.BodyLarge.Font),
				TextXAlignment = flag and Enum.TextXAlignment.Left or Enum.TextXAlignment.Center,
				TextWrapped = true,
				LayoutOrder = props.layoutOrder + 3,
			}),
		})
	end)
end

local function createCompactSubscriptionTitle(props)
	return React.createElement("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = 1,
	}, {
		Layout = React.createElement("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			FillDirection = Enum.FillDirection.Horizontal,
			Padding = UDim.new(0, 24),
		}),
		Icon = React.createElement(ImageSetLabel, {
			LayoutOrder = 1,
			BackgroundTransparency = 1,
			Size = UDim2.new(0, 96, 0, 96),
			ScaleType = Enum.ScaleType.Fit,
			AutomaticSize = Enum.AutomaticSize.X,
			Image = props.itemIcon,
		}),
		SubscriptionInfo = createSubscriptionInfo(props, true), -- inferred equivalent call
	})
end

local function createNormalSubscriptionTitle(props)
	return React.createElement("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = 1,
	}, {
		Layout = React.createElement("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			FillDirection = Enum.FillDirection.Vertical,
			Padding = UDim.new(0, 24),
		}),
		Icon = React.createElement(ImageSetLabel, {
			LayoutOrder = 1,
			BackgroundTransparency = 1,
			Size = UDim2.new(0, 96, 0, 96),
			ScaleType = Enum.ScaleType.Fit,
			AutomaticSize = Enum.AutomaticSize.X,
			Image = props.itemIcon,
		}),
		SubscriptionInfo = createSubscriptionInfo(props, false), -- inferred equivalent call
	})
end

function SubscriptionTitle:getTitleHeight(p: number): number
	if p > 216 then
		return 216
	end
	return 96
end

function SubscriptionTitle:render()
	if self.props.contentHeight > 216 then
		return createNormalSubscriptionTitle(self.props)
	end
	return createCompactSubscriptionTitle(self.props)
end

return SubscriptionTitle
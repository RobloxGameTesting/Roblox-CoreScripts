local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent

local Roact = require(parent3.Roact)
local React = require(parent3.React)
local Otter = require(parent3.Otter)

local UIBlox = require(parent3.UIBlox)
local Foundation = require(parent3.Foundation)
local IconSize = Foundation.Enums.IconSize
local Loading = Foundation.Loading
local normalizeFontFace = Foundation.Utility.normalizeFontFace

local withStyle = UIBlox.Core.Style.withStyle

local MultiTextLocalizer = require(parent2.Locale.MultiTextLocalizer)

local LoadingOverlayState = require(parent.LoadingOverlayState)

local LoadingOverlay = Roact.Component:extend(script.Name)

local options = {
	dampingRatio = 1,
	frequency = 1,
}

function LoadingOverlay:init()
	local binding, v = Roact.createBinding(0)

	self.motor = Otter.createSingleMotor(0)
	self.motor:start()

	self.motor:onStep(v)
	self.animationProgress = binding

	self.motor:setGoal(Otter.spring(if self.props.loadingState ~= nil then 1 else 0, options))
end

function LoadingOverlay:getLoadingMessage(data, loadingState)
	if loadingState == LoadingOverlayState.PurchasingItem then
		return data.PurchasingItem
	elseif loadingState == LoadingOverlayState.PurchasingRobux then
		return data.PurchasingRobux
	elseif loadingState == LoadingOverlayState.WaitingForPurchase then
		return data.WaitingForPurchase
	elseif loadingState == LoadingOverlayState.WaitingForRobux then
		return data.WaitingForRobux
	end
	return nil
end

function LoadingOverlay:didUpdate(p, _)
	local props = self.props

	if p.loadingState ~= props.loadingState then
		self.motor:setGoal(Otter.spring(if props.loadingState ~= nil then 1 else 0, options))
	end
end

function LoadingOverlay:willUnmount()
	self.motor:destroy()
end

function LoadingOverlay:render()
	return Roact.createElement(MultiTextLocalizer, {
		keys = {
			PurchasingItem = { key = "IAPExperience.Loading.Text.PurchasingItem" },
			PurchasingRobux = { key = "IAPExperience.Loading.Text.PurchasingRobux" },
			WaitingForPurchase = { key = "IAPExperience.Loading.Text.WaitingForPurchase" },
			WaitingForRobux = { key = "IAPExperience.Loading.Text.WaitingForRobux" },
		},

		render = function(data)
			return self:renderAlert(data)
		end,
	})
end

function LoadingOverlay:renderAlert(data)
	local props = self.props

	local hasLoadingState = props.loadingState ~= LoadingOverlayState.None and props.loadingState ~= nil
	local loadingMessage = self:getLoadingMessage(data, props.loadingState)

	return withStyle(function(props2)
		local theme = props2.Theme
		local font = props2.Font
		return Roact.createElement("Frame", {
			BackgroundColor3 = theme.BackgroundUIContrast.Color,
			BackgroundTransparency = self.animationProgress:map(function(value)
				if props.showOverlay then
					if props.shouldAnimate then
						return 1 - (1 - theme.BackgroundUIContrast.Transparency) * value
					end
					return theme.BackgroundUIContrast.Transparency
				end

				return 1
			end),

			Size = UDim2.new(1, 0, 1, 0),
			Visible = props.showOverlay,
		}, {
			StopPropagationOverlay = Roact.createElement("TextButton", {
				Active = false,
				BorderSizePixel = 0,
				BackgroundTransparency = 1,
				Selectable = false,
				Size = UDim2.new(1, 0, 1, 0),
				Text = "",
				ZIndex = 0,
			}),
			MiddleContent = Roact.createElement("Frame", {
				Size = UDim2.new(1, 0, 1, 0),
				BorderSizePixel = 0,
				BackgroundTransparency = 1,
				ZIndex = 1,
			}, {
				Layout = Roact.createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Vertical,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					SortOrder = Enum.SortOrder.LayoutOrder,
					Padding = UDim.new(0, 20),
					[Roact.Change.AbsoluteContentSize] = self.onListLayoutAbsoluteContentSizeChanged,
				}),
				Spinner = hasLoadingState and Roact.createElement(Loading, {
					size = IconSize.Large,
					Position = UDim2.fromScale(0.5, 0.5),
					AnchorPoint = Vector2.new(0.5, 0.5),
				}) or nil,
				PreText = loadingMessage and Roact.createElement("TextLabel", {
					LayoutOrder = 1,
					BackgroundTransparency = 1,

					AutomaticSize = Enum.AutomaticSize.XY,
					TextWrapped = true,
					FontFace = normalizeFontFace(props2.Tokens.Typography.BodyLarge.Font),
					Text = loadingMessage,
					TextSize = font.BaseSize * font.Body.RelativeSize,
					TextColor3 = theme.TextDefault.Color,
					TextTransparency = theme.TextDefault.Transparency,
				}) or nil,
			}),
			Children = Roact.createElement("Frame", {
				Size = UDim2.new(1, 0, 1, 0),
				BorderSizePixel = 0,
				BackgroundTransparency = 1,
			}, self.props[Roact.Children]),
		})
	end)
end

return LoadingOverlay
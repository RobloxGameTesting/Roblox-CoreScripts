local CorePackages = game:GetService("CorePackages")
local RobloxGui = game:GetService("CoreGui").RobloxGui
local Roact = require(CorePackages.Packages.Roact)

local Constants = require(script.Parent.Parent.Constants)

local CheckboxDropdown = Roact.Component:extend("CheckboxDropdown")

function CheckboxDropdown:render()
	local children = self.props[Roact.Children] or {}
	local absolutePosition = self.props.absolutePosition
	local frameWidth = self.props.frameWidth
	local elementHeight = self.props.elementHeight
	local numElements = self.props.numElements
	local dropdownTargetGui = self.props.dropdownTargetGui

	local onCloseCheckbox = self.props.onCloseCheckbox

	local yOffset = elementHeight * numElements
	local udim = UDim2.new(0, frameWidth, 0, 24 + yOffset)

	return Roact.createElement(Roact.Portal, {
		target = dropdownTargetGui ~= nil and dropdownTargetGui or game:GetService("CoreGui").DevConsoleMaster,
	}, {
		InputCatcher = Roact.createElement("Frame", {
			Size = UDim2.new(1, 0, 1, 0),
			Position = UDim2.new(0, 0, 0, 0),
			BackgroundTransparency = 1,

			[Roact.Event.InputEnded] = onCloseCheckbox,
		}, {
			OuterFrame = Roact.createElement("ImageButton", {
				Size = udim,
				AutoButtonColor = false,
				Position = absolutePosition,
				BackgroundColor3 = Constants.Color.TextBoxGray,
				BackgroundTransparency = 0,
			}, {
				innerFrame = Roact.createElement("Frame", {
					Position = UDim2.new(0, 12, 0, 12),
					Size = UDim2.new(0, frameWidth, 0, yOffset),
					BackgroundTransparency = 1,
				}, children),
			}),
		}),
	})
end

return CheckboxDropdown
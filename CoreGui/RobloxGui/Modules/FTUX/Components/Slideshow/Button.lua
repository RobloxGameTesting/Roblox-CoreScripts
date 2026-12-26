local CorePackages = game:GetService("CorePackages")

local React = require(CorePackages.Packages.React)
local UIBlox = require(CorePackages.Packages.UIBlox)
local button = UIBlox.App.Button.Button
local ButtonType = UIBlox.App.Button.Enum.ButtonType
local useStyle = UIBlox.Core.Style.useStyle

local Package = script.Parent.Parent.Parent
local FTUXSlideshowData = require(Package.Resources.FTUXSlideshowData)
local withLocalization = require(CorePackages.Workspace.Packages.Localization).withLocalization

local PlatformEnum = require(Package.Enums.PlatformEnum)
local ButtonEnum = require(Package.Enums.ButtonEnum)

local function SlideshowButton(props)
	local style = useStyle()

	local font = style.Font

	local ftuxSlideshowData = FTUXSlideshowData[props.platform]
	local currentIndex = props.currentIndex
	local increaseCurrentIndex = props.increaseCurrentIndex
	local button2 = ftuxSlideshowData[currentIndex].button

	return withLocalization({
		skip = "CoreScripts.VRFTUX.Action.Skip",
		next = "CoreScripts.VRFTUX.Action.Next",
	})(function(p)
		local buttonType = ButtonType.Secondary
		local text = p.skip
		if button2 == ButtonEnum.NextButton then
			buttonType = ButtonType.PrimaryContextual
			text = p.next
		end

		return React.createElement(button, {
			buttonType = buttonType,
			text = text,
			fontStyle = font.Body,
			layoutOrder = 4,
			size = UDim2.new(1, 0, 0.6, 0),
			onActivated = increaseCurrentIndex,
		})
	end)
end

return SlideshowButton
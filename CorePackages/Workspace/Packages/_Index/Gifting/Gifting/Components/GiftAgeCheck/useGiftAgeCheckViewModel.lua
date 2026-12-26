local Gifting = script:FindFirstAncestor("Gifting")
local parent = Gifting.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)

local GiftAgeCheckView = require(script.Parent.GiftAgeCheckView)

local function useGiftAgeCheckViewModel(data)
	local mobileSnapPoint = Foundation.Hooks.useScaledValue(363)
	local scaledValue = Foundation.Hooks.useScaledValue(320)
	local scaledValue2 = Foundation.Hooks.useScaledValue(180)
	local udim = React.useMemo(function()
		return UDim2.fromOffset(scaledValue, scaledValue2)
	end, { scaledValue, scaledValue2 })

	return {
		isOpen = data.isOpen,
		titleText = data.copy.titleText,
		descriptionText = data.copy.descriptionText,
		continueLabel = data.copy.continueLabel,
		mobileSnapPoint = mobileSnapPoint,
		pictogramSize = udim,
		onContinue = data.onContinue,
		onClose = data.onClose,
	}
end

return useGiftAgeCheckViewModel
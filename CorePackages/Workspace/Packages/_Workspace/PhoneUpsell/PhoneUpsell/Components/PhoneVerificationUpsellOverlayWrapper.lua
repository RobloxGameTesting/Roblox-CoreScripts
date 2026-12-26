local PhoneUpsell = script:FindFirstAncestor("PhoneUpsell")
local parent = PhoneUpsell.Parent

local React = require(parent.React)

local PhoneVerificationUpsellOverlay = require(PhoneUpsell.Components.PhoneVerificationUpsellOverlay)
local UpsellContainer = require(PhoneUpsell.Components.UpsellContainer)
local PhoneVerificationStatusOverlay = require(PhoneUpsell.Components.PhoneVerificationStatusOverlay)

local Cryo = require(parent.Cryo)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local mergeProps = require(PhoneUpsell.Utils.mergeProps)
local UIBlox = require(parent.UIBlox)
local Images = UIBlox.App.ImageSet.Images
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel

local FFlagFixUpsellVerificationToNavigateToOverlays = require(PhoneUpsell.Flags.FFlagFixUpsellVerificationToNavigateToOverlays)

local functions = {
	onSuccess = function() end,
	closeUpsell = function() end,
}

local function PhoneVerificationUpsellOverlayWrapper(props)
	local mergedProps = mergeProps(functions, props)

	local state, setState = React.useState(false)

	local image = React.createElement(ImageSetLabel, {
		Size = UDim2.fromOffset(40, 40),
		Image = Images["icons/status/success_large"],
		BackgroundTransparency = 1,
	})

	local function onSuccess()
		setState(true)
		task.delay(3, function()
			if FFlagFixUpsellVerificationToNavigateToOverlays then
				mergedProps.closeUpsell()
				mergedProps.onSuccess()
			else
				mergedProps.onSuccess()
				mergedProps.closeUpsell()
			end
		end)
	end

	local localization = useLocalization({
		verifySuccessKey = "Feature.VerificationUpsell.Heading.VerifiedSuccessfully.V2",
	})

	return React.createElement(React.Fragment, nil, {
		PhoneVerificationUpsellOverlay = React.createElement(
			UpsellContainer,
			Cryo.Dictionary.join(mergedProps, { onSuccess = onSuccess })
		),
		SuccessOverlay = state
			and React.createElement(PhoneVerificationStatusOverlay, {
				image = image,
				text = localization.verifySuccessKey,
			}),
	})
end

return PhoneVerificationUpsellOverlayWrapper
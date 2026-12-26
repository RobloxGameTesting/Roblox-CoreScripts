local InExperienceShop = script:FindFirstAncestor("InExperienceShop")
local parent = InExperienceShop.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useLocalization = require(parent.Localization).Hooks.useLocalization

local FeedbackAlert = Foundation.FeedbackAlert
local AlertSeverity = Foundation.Enums.AlertSeverity

local v = { message = "Feature.InExperienceShop.Label.PreviewBanner" }

local function CreatorEarlyAccessBanner(props)
	local localization = useLocalization(v)

	return React.createElement(FeedbackAlert, {
		severity = AlertSeverity.Info,
		title = localization.message,
		LayoutOrder = props.LayoutOrder,
		testId = "CreatorEarlyAccessBanner",
	})
end

return CreatorEarlyAccessBanner
local PhoneUpsell = script:FindFirstAncestor("PhoneUpsell")
local parent = PhoneUpsell.Parent

local upsellCardModalAction = require(PhoneUpsell.DuplicateAnalytics.upsellCardModalAction)
local upsellCardFormInteraction = require(PhoneUpsell.DuplicateAnalytics.upsellCardFormInteraction)
local EventStreamConstants = require(PhoneUpsell.DuplicateAnalytics.EventStreamConstants)
local RoactAnalytics = require(parent.RoactServiceTags).RoactAnalytics

local RoactAnalyticsAuthEvents = {}
function RoactAnalyticsAuthEvents.get(p)
	local roactAnalytic = RoactAnalytics.get(p)

	local functions = {}

	function functions.reportModalShownWithSection(p, p2, p3)
		upsellCardModalAction(
			roactAnalytic.EventStream,
			p,
			"",
			EventStreamConstants.ActionType.Shown,
			p2,
			p3
		)
	end

	function functions.reportModalShownWithSectionAndError(p, p2, p3, p4, p5)
		upsellCardModalAction(
			roactAnalytic.EventStream,
			p,
			p2,
			EventStreamConstants.ActionType.Shown,
			p3,
			p4,
			p5
		)
	end

	function functions.reportModalDismissedWithSection(p, p2, p3)
		upsellCardModalAction(
			roactAnalytic.EventStream,
			p,
			"",
			EventStreamConstants.ActionType.Dismiss,
			p2,
			p3
		)
	end

	function functions.reportModalActionWithSection(p, p2, p3, p4, p5, p6)
		upsellCardModalAction(roactAnalytic.EventStream, p, p2, p3, p4, p5, p6)
	end

	function functions.reportInteractWithActionAndSection(p, p2, p3, p4, p5, p6)
		upsellCardFormInteraction(roactAnalytic.EventStream, p, p2, p3, p4, p5, p6)
	end

	return functions
end

return RoactAnalyticsAuthEvents
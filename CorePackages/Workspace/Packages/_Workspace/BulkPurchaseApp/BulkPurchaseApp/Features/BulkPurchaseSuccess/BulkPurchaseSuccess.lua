local BulkPurchaseApp = script:FindFirstAncestor("BulkPurchaseApp")
local parent = BulkPurchaseApp.Parent
local React = require(parent.React)
local useLocalization = require(parent.Localization).Hooks.useLocalization

local AlertPrompt = require(BulkPurchaseApp.Components.AlertPrompt)

local function BulkPurchaseSuccess(props)
	local localization = useLocalization({
		title = "CoreScripts.BulkPurchasePrompt.SuccessPrompt.Heading",
		bodyText = "CoreScripts.BulkPurchasePrompt.SuccessPrompt.Body",
		dismissCTA = "CoreScripts.BulkPurchasePrompt.CompletedPrompt.DismissCTA",
	})
	return React.createElement(AlertPrompt, {
		title = localization.title,
		bodyText = localization.bodyText:gsub("{.*}", tostring(props.itemCount)),
		dismissCTA = localization.dismissCTA,
		onDismiss = props.onDismiss,
	})
end

return BulkPurchaseSuccess
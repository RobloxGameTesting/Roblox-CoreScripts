local CommercePurchaseApp = script:FindFirstAncestor("CommercePurchaseApp")
local parent = CommercePurchaseApp.Parent
local React = require(parent.React)

local CommercePurchaseError = require(script.Parent.CommercePurchaseError)
local useCommercePurchaseErrorProps = require(script.Parent.useCommercePurchaseErrorProps)

local function CommercePurchaseErrorContainer()
	local commercePurchaseErrorProps = useCommercePurchaseErrorProps()
	return React.createElement(CommercePurchaseError, commercePurchaseErrorProps)
end

return CommercePurchaseErrorContainer
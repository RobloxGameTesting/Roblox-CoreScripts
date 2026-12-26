local CommercePurchaseApp = script:FindFirstAncestor("CommercePurchaseApp")
local parent = CommercePurchaseApp.Parent
local Rodux = require(parent.Rodux)
local currentToastMessagesReducer = require(parent.ToastLite).Reducers.CurrentToastMessagesReducer

local PromptStateReducer = require(script.Parent.PromptStateReducer)

return Rodux.combineReducers({
	commercePurchaseState = PromptStateReducer,
	currentToastMessages = currentToastMessagesReducer,
})
local parent = script:FindFirstAncestor("ExpChat").Parent

local ChatModerationStatusHydrationMiddleware = require(parent.AppChat.ChatModerationStatusHydrationMiddleware)
local ExpChatShared = require(parent.ExpChatShared)
local Rodux = require(parent.Rodux)

local RaiseActionAsEventMiddleware = ExpChatShared.RaiseActionAsEventMiddleware
local installReducer = require(script.Parent.installReducer)
local stickyTabMiddleware = require(script.Parent.StickyTabs.stickyTabMiddleware)

local FFlagAppChatReactiveFeatureRestrictions = require(parent.SharedFlags).FFlagAppChatReactiveFeatureRestrictions
local FFlagExpChatStickyTabs = require(parent.SharedFlags).FFlagExpChatStickyTabs

local function createStore(p)
	if FFlagExpChatStickyTabs then
		return Rodux.Store.new(
			installReducer,
			p,
			if FFlagAppChatReactiveFeatureRestrictions then {
				Rodux.thunkMiddleware,
				ChatModerationStatusHydrationMiddleware,
				RaiseActionAsEventMiddleware,
				stickyTabMiddleware,
			} else {
				Rodux.thunkMiddleware,
				RaiseActionAsEventMiddleware,
				stickyTabMiddleware,
			}
		)
	end
	return Rodux.Store.new(
		installReducer,
		p,
		if FFlagAppChatReactiveFeatureRestrictions then {
			Rodux.thunkMiddleware,
			ChatModerationStatusHydrationMiddleware,
			RaiseActionAsEventMiddleware,
		} else {
			Rodux.thunkMiddleware,
			RaiseActionAsEventMiddleware,
		}
	)
end

return createStore
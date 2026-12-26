local SocialContextToasts = script:FindFirstAncestor("SocialContextToasts")
local parent = SocialContextToasts.Parent
local Hooks = require(parent.RoactUtils).Hooks
local useSelector = Hooks.RoactRodux.useSelector
local React = require(parent.React)

local NotificationsCommon = require(parent.NotificationsCommon)
local DeeplinkConfirmationModal = NotificationsCommon.DeeplinkConfirmationModal

local function ConfirmationModalRoot()
	local result = useSelector(function(p)
		return p.ConfirmationModal
	end)
	return {
		DeeplinkConfirmationModal = result
			and result.isOpen
			and React.createElement(DeeplinkConfirmationModal, {
				closeCallback = result.closeCallback,
			}),
	}
end

return ConfirmationModalRoot
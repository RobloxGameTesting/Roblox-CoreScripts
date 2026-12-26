local InlineRichText = script:FindFirstAncestor("InlineRichText")
local parent = InlineRichText.Parent

local NotificationModalsManager = require(parent.NotificationModalsManager)
local React = require(parent.React)
local useLocalization = require(parent.Localization).Hooks.useLocalization

local Types = require(InlineRichText.Types)

local function useShowErrorToast(p)
	local localization = useLocalization({ errorToastText = "CommonUI.Messages.Response.SomethingWentWrong" })
	local toastTitle = if p.errorToastTextOverride and p.errorToastTextOverride ~= ""
		then p.errorToastTextOverride
		else localization.errorToastText

	return React.useCallback(function()
		NotificationModalsManager.SetUIBloxToast({
			toastTitle = toastTitle,
			sequenceNumber = DateTime.now().UnixTimestamp,
		})
	end, { toastTitle })
end

return useShowErrorToast
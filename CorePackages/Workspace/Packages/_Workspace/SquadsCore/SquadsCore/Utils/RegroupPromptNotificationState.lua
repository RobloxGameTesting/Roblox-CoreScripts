local GuiService = game:GetService("GuiService")
local RegroupPromptNotificationState = {}

local activeNotifId
local activeSquadId

function RegroupPromptNotificationState.setActive(p, active: string?)
	activeNotifId = p
	activeSquadId = active
end

function RegroupPromptNotificationState.getActiveNotifId()
	return activeNotifId
end

function RegroupPromptNotificationState.getActiveSquadId()
	return activeSquadId
end

function RegroupPromptNotificationState.clearActive(p)
	if p == nil or activeNotifId == p then
		activeNotifId = nil
		activeSquadId = nil
	end
end

function RegroupPromptNotificationState.dismissNotification(p)
	if p == nil then
		return
	end
	pcall(function()
		GuiService:DismissNotification(p)
	end)
	RegroupPromptNotificationState.clearActive(p)
end

return RegroupPromptNotificationState
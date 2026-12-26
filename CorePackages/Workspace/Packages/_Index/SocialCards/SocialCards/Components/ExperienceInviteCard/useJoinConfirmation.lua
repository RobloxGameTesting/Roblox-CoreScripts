local parent = script.Parent
local socialCardsParent = parent:FindFirstAncestor("SocialCards").Parent

local React = require(socialCardsParent.React)

local InviteTypes = require(parent.InviteTypes)
local JoinConfirmationDialog = require(parent.JoinConfirmationDialog)
local willLeaveCurrentExperience = require(parent.willLeaveCurrentExperience)

local function useJoinConfirmation(onJoin, p)
	local text = `{p.universeId}:{p.actorId}`

	local state, setState = React.useState(nil)
	local ref = React.useRef(false)

	local onJoin2 = React.useCallback(function()
		ref.current = false
		setState(text)
	end, { text })
	local onCancel = React.useCallback(function()
		setState(nil)
	end, {})
	local onConfirm = React.useCallback(function()
		if ref.current or onJoin == nil then
			return
		end
		ref.current = true
		setState(nil)
		onJoin()
	end, { onJoin })

	React.useEffect(function()
		if onJoin == nil then
			setState(nil)
		end
	end, { onJoin })
	React.useEffect(function()
		setState(nil)
	end, { text })

	if onJoin == nil or not willLeaveCurrentExperience() then
		return { onJoin = onJoin, dialog = nil }
	end
	return {
		onJoin = onJoin2,
		dialog = if state == text
			then React.createElement(JoinConfirmationDialog, {
				isSameExperience = string.format("%d", game.GameId) == p.universeId,
				onConfirm = onConfirm,
				onCancel = onCancel,
			})
			else nil,
	}
end

return useJoinConfirmation
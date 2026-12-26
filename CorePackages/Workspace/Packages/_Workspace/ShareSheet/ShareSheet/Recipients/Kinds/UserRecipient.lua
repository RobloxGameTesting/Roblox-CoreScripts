local ShareSheet = script:FindFirstAncestor("ShareSheet")
local parent = ShareSheet.Parent

local React = require(parent.React)

local RecipientKind = require(script.Parent.RecipientKind)
local UserProfile = require(parent.DataHydration.UserProfile)
local useExternalChatUserEligibility = require(parent.AppChat.useExternalChatUserEligibility)

local function create(userId: string)
	return { kind = "user", id = `user:{userId}`, userId = userId }
end

local function useEligibility(p)
	local externalChatUserEligibility = useExternalChatUserEligibility({ isActive = p.isActive and #p.recipients > 0 })

	return React.useMemo(function()
		return {
			isLoading = externalChatUserEligibility.isLoading,
			isEligible = function()
				return externalChatUserEligibility.isEligible
			end,
		}
	end, { externalChatUserEligibility })
end

return {
	create = create,
	kind = {
		useEligibility = useEligibility,
		canSend = function(p, p2)
			return p.canSendToUser(p2.userId)
		end,
		send = function(p, p2, p3)
			return p.sendToUser(p2.userId, p3)
		end,
		getName = function(p, p2)
			local info = UserProfile.getAndFetchUserInfo(p.userId).info(p2)
			return if info then info.displayName else ""
		end,
		getParticipantIds = function(p)
			return { p.userId }
		end,
	},
}
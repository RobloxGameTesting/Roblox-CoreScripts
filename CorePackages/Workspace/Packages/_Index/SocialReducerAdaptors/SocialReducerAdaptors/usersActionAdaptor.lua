local SocialReducerAdaptors = script:FindFirstAncestor("SocialReducerAdaptors")
local dependencies = require(SocialReducerAdaptors.dependencies)
local llama = dependencies.llama

return function(p)
	local function userUpdatedFromUser(user)
		return p.Actions.UserUpdated({
			id = user.id,
			username = user.name,
			displayName = user.displayName,
			hasVerifiedBadge = user.hasVerifiedBadge,
			created = user.created,
		})
	end

	return {
		AddUser = function(p)
			return { userUpdatedFromUser(p.user) }
		end,

		AddUsers = function(p)
			return llama.Dictionary.values(llama.Dictionary.map(p.users, userUpdatedFromUser))
		end,
	}
end
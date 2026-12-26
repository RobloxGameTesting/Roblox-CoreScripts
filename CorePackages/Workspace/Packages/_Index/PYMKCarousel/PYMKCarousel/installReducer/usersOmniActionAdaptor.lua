local PYMKCarousel = script:FindFirstAncestor("PYMKCarousel")
local dependencies = require(PYMKCarousel.dependencies)

local SocialCommon = dependencies.SocialCommon
local RoduxUsers = dependencies.RoduxUsers
local transformOmniRecommendationsToActions = require(script.Parent.transformOmniRecommendationsToActions)
local OmniTypes = require(PYMKCarousel.Common.OmniTypes)
local ContextualInfoTypes = SocialCommon.Enums.ContextualInfoTypes

local function fn(data)
	local v

	if data.contextType == ContextualInfoTypes.Contacts then
		v = {
			id = data.ContactId or tostring(data.userId),
			username = data.ContactName or "",
			displayName = data.ContactName or "",
		}
	else
		v = {
			id = tostring(data.userId),
			username = data.userName,
			displayName = data.displayName,
		}
	end
	return RoduxUsers.Actions.UserUpdated(v)
end

return function(p)
	return {
		AddContentMetadata = function(path)
			return { path }
		end,
		AddOmniRecommendations = function(p2)
			return transformOmniRecommendationsToActions(
				p2.recommendations or {},
				p,
				fn
			)
		end,
	}
end
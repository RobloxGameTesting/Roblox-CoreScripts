local Package = script.Parent.Parent.Parent
local dependencies = require(Package.dependencies)
local parent = Package.Parent
local React = require(parent.React)
local Dash = require(parent.Dash)

local UserList = require(parent.UserList)

local EntityType = UserList.Enums.EntityType

local recommendationContextType = dependencies.RoduxFriends.Enums.RecommendationContextType
local DirectRecommendationTypes = require(Package.Common.DirectRecommendationTypes)

local function usePYMKCarouselUserEntitiesList(p)
	return React.useMemo(function()
		return Dash.map(
			Dash.filter(p, function(p)
				return not p.isButtonTile and not p.isTooltip
			end),
			function(p)
				return {
					id = p.id,
					type = if p.recommendationContextType == recommendationContextType.Contacts
						then EntityType.Contact
						else EntityType.User,
				}
			end
		)
	end, { p })
end

return usePYMKCarouselUserEntitiesList
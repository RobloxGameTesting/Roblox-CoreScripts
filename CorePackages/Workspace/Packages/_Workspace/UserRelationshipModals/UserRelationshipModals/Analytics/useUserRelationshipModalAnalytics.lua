local UserRelationshipModals = script:FindFirstAncestor("UserRelationshipModals")
local parent = UserRelationshipModals.Parent

local React = require(parent.React)

local AnalyticsSetup = require(script.Parent.AnalyticsSetup)

local RelationshipTypes = require(script.Parent.RelationshipTypes)

local function useUserRelationshipModalAnalytics(relationshipType, p: number, targetUserId: number)
	local analyticsSetup = React.useMemo(function()
		return AnalyticsSetup({
			infoForAllEvents = {
				relationshipType = relationshipType,
				targetUserId = targetUserId,
			},
		})
	end, { relationshipType, p, targetUserId })
	return analyticsSetup
end

return useUserRelationshipModalAnalytics
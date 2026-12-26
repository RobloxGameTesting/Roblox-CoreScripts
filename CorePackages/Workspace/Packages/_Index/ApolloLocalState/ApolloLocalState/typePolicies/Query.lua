local parent = script:FindFirstAncestor("ApolloLocalState").Parent

local ApolloClient = require(parent.ApolloClient)
local Cryo = require(parent.Cryo)

local mergeListsWithoutDuplicates = require(script.Parent.utils.mergeListsWithoutDuplicates)

return {
	fields = {
		omniFeedItem = {},
		profilesInsightsByUserIds = {
			read = function(_, _, object)
				local references = {}

				for _, targetUserId in pairs(object.args.userIds) do
					local reference = object:toReference({
						__typename = "ProfileInsights",
						targetUserId = targetUserId,
					})
					table.insert(references, reference)

					local canRead = object:canRead(reference)
					if not canRead then
						return nil
					end
				end

				return references
			end,
		},
		userProfiles = {
			read = function(_, _, object)
				local references = {}
				for _, id in object.args.userIds do
					local reference = object:toReference({
						__typename = "UserProfile",
						id = id,
					})
					table.insert(references, reference)

					local canRead = object:canRead(reference)
					if not canRead then
						return nil
					end
				end

				return references
			end,
		},

		allFriendsByUserId = {
			keyArgs = { "userId", "sort" },
			merge = function(_, p, p2)
				if not p then
					return p2
				end

				if p.nextCursor == p2.curCursor then
					local friends = mergeListsWithoutDuplicates(
						p and p.friends,
						p2 and p2.friends,
						"__ref"
					)

					return Cryo.Dictionary.join(p2, { friends = friends })
				end

				return p
			end,
		},

		onlineFriendsByUserId = {
			keyArgs = { "userId", "sort" },
			read = function(_, p, object)
				if not p then
					return p
				end

				local filtered = Cryo.List.filter(p, function(p)
					local field = object:readField("presence", p)
					local field2 = object:readField("userPresenceType", field)

					return field2 and field2 ~= "Offline"
				end)

				return filtered
			end,
		},
	},
}
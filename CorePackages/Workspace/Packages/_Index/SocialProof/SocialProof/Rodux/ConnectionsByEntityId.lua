local SocialProof = script:FindFirstAncestor("SocialProof")
local parent = SocialProof.Parent
local Rodux = require(parent.Rodux)
local Cryo = require(parent.Cryo)
local NetworkingSocialProof = require(SocialProof.Networking.NetworkingSocialProof)

return Rodux.createReducer({}, {
	[NetworkingSocialProof.GetConnectionsByEntityId.Succeeded.name] = function(p, p2)
		local dict = {}
		local connections = p2.responseBody.connections
		local totalCount = p2.responseBody.totalCount
		local entityId = p2.postBody.entityId
		local entityType = p2.postBody.entityType
		local connectionType = p2.postBody.connectionType

		if not dict[connectionType] then
			dict[connectionType] = {}
		end
		if not dict[connectionType][entityType] then
			dict[connectionType][entityType] = {}
		end

		local mapped = {}
		if connections then
			mapped = Cryo.List.map(connections, function(connection)
				return tostring(connection.id)
			end)
		end

		dict[connectionType][entityType][entityId] = {
			totalConnections = totalCount,
			userIds = mapped,
		}

		return Cryo.Dictionary.union(p, dict)
	end,
})